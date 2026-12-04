// Escucha paquetes OpenTrack UDP (6 doubles LE) y los muestra.
// Úsalo ANTES de abrir OpenTrack para confirmar que el iPhone llega a la PC.
// Uso: node monitor.js [puerto=4242]
const dgram = require('dgram');
const os = require('os');
const port = Number(process.argv[2] || 4242);
const sock = dgram.createSocket('udp4');
let count = 0, last = Date.now(), rate = 0;

sock.on('message', (msg, rinfo) => {
  if (msg.length < 48) return console.log(`Paquete raro (${msg.length} bytes) de ${rinfo.address}`);
  const v = [0, 1, 2, 3, 4, 5].map(i => msg.readDoubleLE(i * 8));
  count++;
  const now = Date.now();
  if (now - last >= 1000) { rate = count; count = 0; last = now; }
  process.stdout.write(
    `\r${rinfo.address}  yaw ${v[3].toFixed(1).padStart(7)}  pitch ${v[4].toFixed(1).padStart(7)}  roll ${v[5].toFixed(1).padStart(7)}  | ${rate} Hz   `);
});

sock.bind(port, () => {
  const ips = Object.values(os.networkInterfaces()).flat()
    .filter(i => i && i.family === 'IPv4' && !i.internal).map(i => i.address);
  console.log(`Escuchando UDP en puerto ${port}. IP(s) de esta PC: ${ips.join(', ')}`);
  console.log('Pon una de estas IPs en la app del iPhone. Ctrl+C para salir.');
});
