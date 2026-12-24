// Comprueba que la dirección sirve exactamente lo que hay en build/pwa. Compara la huella que
// devuelve Firebase (ETag) con la que calculó al subir, sin descargar los archivos: así no gasta
// el límite diario de descarga. La huella depende de la compresión, por eso se pide gzip.
// Uso, desde la raíz: node verificar_publicacion.mjs [https://ebv-2027.web.app]
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { normalize } from 'node:path';

const base = (process.argv[2] ?? 'https://ebv-2027.web.app').replace(/\/+$/, '');
const folder = 'build/pwa';
// Firebase nombra este registro con la ruta del sistema («build\\pwa» en Windows).
const cacheName = `hosting.${Buffer.from(normalize(folder)).toString('base64').replace(/=+$/, '')}.cache`;
const uploaded = new Map(readFileSync(`.firebase/${cacheName}`, 'utf8').trim().split('\n').map((line) => {
	const [name, time, hash] = line.trim().split(',');
	return [name, { time: Number(time), hash }];
}));

const problems = [];
const files = readdirSync(folder).filter((name) => !name.startsWith('.'));
await Promise.all(files.map(async (name) => {
	const entry = uploaded.get(name);
	// La fecha descarta una exportación nueva que todavía no se subió.
	if (!entry || Math.abs(entry.time - statSync(`${folder}/${name}`).mtimeMs) > 1) {
		problems.push(`${name}: la exportación local no es la que se subió`);
		return;
	}
	try {
		const response = await fetch(`${base}/${name}`, { method: 'HEAD', headers: { 'Accept-Encoding': 'gzip' } });
		const served = (response.headers.get('etag') ?? '').replace(/^W\//, '').replaceAll('"', '');
		if (!response.ok) problems.push(`${name}: responde ${response.status}`);
		else if (served !== entry.hash) problems.push(`${name}: se sirve otra versión`);
	} catch (error) {
		problems.push(`${name}: ${error.message}`);
	}
}));
if (!files.includes('index.pck')) problems.push('falta index.pck en la exportación');
for (const problem of problems.sort()) console.log(`ERROR ${problem}`);
console.log(problems.length ? `Resultado: ${problems.length} problemas` : `Resultado: ${files.length} archivos publicados, todos correctos`);
process.exitCode = problems.length ? 1 : 0;
