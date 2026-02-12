const Websocket = require('ws')
const port = 8080
const wss = new Websocket.Server({
    port: port
})

let players = {}

const COLORS = ['red', 'blue', 'green', 'orange', 'purple', 'yellow']

function randomColor() {
    return COLORS[Math.floor(Math.random() * COLORS.length)]
}

function broadcast() {
    const state = JSON.stringify({
        type: 'state', players
    })

    wss.clients.forEach(c => {
        if (c?.readyState === Websocket.OPEN) {
            c.send(state)
        }
    })

}



wss.on('connection', ws => {
    const id = Math.random().toString(36).substring(2, 9)

    players[id] = { x: 100, y: 100, color: randomColor() }

    ws.on('message', msg => {
        const data = JSON.parse(msg)
        if (data?.type === 'move') {
            players[id].x += data?.dx;
            players[id].y += data?.dy;
        }

        broadcast()
    })

    ws.on('close', () => {
        delete players[id];
        broadcast()
    })


})

console.log(`Websocket server running on port ${port}`)