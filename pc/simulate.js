// Simula una cabeza girando lado a lado y la envía a OpenTrack (UDP over network).
// Sirve para probar OpenTrack + Assetto Corsa sin iPhone.
// Uso: node simulate.js [host=127.0.0.1] [puerto=4242]
const dgram = require('dgram');
const host = process.argv[2] || '127.0.0.1';
const port = Number(process.argv[3] || 4242);
const sock = dgram.createSocket('udp4');
const t0 = Date.now();

console.log(`Enviando cabeza simulada a ${host}:${port} a 60 Hz. Ctrl+C para salir.`);
setInterval(() => {
  const t = (Date.now() - t0) / 1000;
  const yaw = 40 * Math.sin(t * 0.8);     // mira izquierda/derecha
  const pitch = 8 * Math.sin(t * 0.5);    // un poco arriba/abajo
  const roll = 4 * Math.sin(t * 0.3);
  const buf = Buffer.alloc(48);
  [0, 0, 0, yaw, pitch, roll].forEach((v, i) => buf.writeDoubleLE(v, i * 8));
  sock.send(buf, port, host);
}, 1000 / 60);
