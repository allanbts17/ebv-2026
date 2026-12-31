// Juega la PWA exportada en un navegador oculto y sin sonido, con pantalla táctil de celular:
//   1. primera visita: abre, resuelve un reto y lo guarda;
//   2. sin conexión: con el servidor apagado, vuelve a abrir y sigue donde quedó;
//   3. actualización: quien tenía la versión publicada recibe la nueva sin perder su avance.
// Antes: exportar en build/pwa y grabar los toques con `python tools/run_qa.py --group web`.
// Uso: node tools/web/probar_pwa.mjs [chromium|firefox|webkit] [--sin-publicada] [--con-ventana]
// Con --con-ventana, el navegador se ve: Firefox en Linux sin tarjeta gráfica solo tiene WebGL2 así.
// Deja capturas en build/qa/pwa-<navegador>/.
import { createReadStream, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { dirname, extname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { brotliCompressSync, constants } from 'node:zlib';
import * as playwright from 'playwright';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const NEW_BUILD = join(ROOT, 'build/pwa');
const PUBLISHED_URL = 'https://ebv-2027.web.app/';
const PUBLISHED = join(ROOT, 'build/qa', `pwa-publicada-${process.pid}`);
const name = process.argv.slice(2).find((option) => !option.startsWith('--')) ?? 'chromium';
const skipsPublished = process.argv.includes('--sin-publicada');
const headless = !process.argv.includes('--con-ventana');
const SHOTS = join(ROOT, 'build/qa', `pwa-${name}`);
const route = JSON.parse(readFileSync(join(ROOT, 'build/qa/ruta_web.json'), 'utf8'));
// Lo que descarga un dispositivo nuevo, comprimido. El 27-12-2026 eran unos 28 MB.
const MAX_DOWNLOAD_MB = 32;
const LOAD_MS = 90000;
// Sin tarjeta gráfica el juego va lento: se espera más que un niño entre toque y toque.
const TAP_PAUSE_MS = 2000;
// Para recibir una versión nueva hay que abrir el juego dos veces (docs/PENDIENTES.md).
const MAX_OPENINGS_TO_UPDATE = 3;
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png' };

const wait = (ms) => new Promise((done) => setTimeout(done, ms));
const problems = [];
function check(condition, text) {
	console.log(`${condition ? '  ok   ' : '  FALLA '}${text}`);
	if (!condition) problems.push(text);
	return condition;
}

/** Un servidor local que se puede apagar y cambiar de versión sin cambiar de dirección. */
async function serve(folder) {
	const site = { folder, isUp: true };
	const server = createServer((request, response) => {
		if (!site.isUp) {
			request.socket.destroy();
			return;
		}
		const path = decodeURIComponent(new URL(request.url, 'http://x').pathname);
		const file = join(site.folder, path.endsWith('/') ? `${path}index.html` : path);
		if (!file.startsWith(site.folder) || !existsSync(file) || !statSync(file).isFile()) {
			response.writeHead(404).end();
			return;
		}
		response.writeHead(200, { 'Content-Type': TYPES[extname(file)] ?? 'application/octet-stream', 'Cache-Control': 'no-cache' });
		createReadStream(file).pipe(response);
	});
	await new Promise((done) => server.listen(0, '127.0.0.1', done));
	site.url = `http://localhost:${server.address().port}/`;
	site.turnOff = () => { site.isUp = false; server.closeAllConnections(); };
	site.close = () => { server.close(); server.closeAllConnections(); };
	return site;
}

// Todo el sonido pasa por un volumen en cero, sin cambiar los ajustes del juego.
function silence() {
	// El WebKit de Playwright para Windows no tiene Web Audio.
	if (!('AudioNode' in window)) return;
	const connect = AudioNode.prototype.connect;
	AudioNode.prototype.connect = function (target, ...rest) {
		if (target instanceof AudioDestinationNode && !this.isSilencer) {
			const gain = target.context.createGain();
			gain.gain.value = 0;
			gain.isSilencer = true;
			connect.call(gain, target);
			return connect.call(this, gain, ...rest);
		}
		return connect.call(this, target, ...rest);
	};
	if ('speechSynthesis' in window) SpeechSynthesis.prototype.speak = () => {};
}

// Los archivos de user:// viven en IndexedDB, junto con sus carpetas.
async function readStorage(page) {
	return page.evaluate(() => new Promise((done, fail) => {
		const request = indexedDB.open('/userfs');
		request.onerror = () => fail(request.error);
		request.onsuccess = () => {
			const database = request.result;
			const found = [];
			if (!database.objectStoreNames.contains('FILE_DATA')) {
				database.close();
				done(found);
				return;
			}
			const cursor = database.transaction('FILE_DATA').objectStore('FILE_DATA').openCursor();
			cursor.onsuccess = () => {
				if (!cursor.result) {
					database.close();
					done(found);
					return;
				}
				const { mode, contents } = cursor.result.value;
				found.push({ path: cursor.result.key, mode, text: contents ? new TextDecoder().decode(contents) : null });
				cursor.result.continue();
			};
		};
	}));
}

/** Deja en este navegador lo que otro tenía guardado. */
async function writeStorage(page, entries) {
	await page.evaluate((files) => new Promise((done, fail) => {
		const request = indexedDB.open('/userfs');
		request.onsuccess = () => {
			const transaction = request.result.transaction('FILE_DATA', 'readwrite');
			for (const { path, mode, text } of files) {
				const entry = { timestamp: new Date(), mode };
				if (text !== null) entry.contents = new TextEncoder().encode(text);
				transaction.objectStore('FILE_DATA').put(entry, path);
			}
			transaction.oncomplete = () => { request.result.close(); done(); };
			transaction.onerror = () => fail(transaction.error);
		};
	}), entries);
}

function solvedIn(entries) {
	const saved = entries.find(({ path }) => path.endsWith(`/${route.progress_file}`));
	return saved ? JSON.parse(saved.text).points?.[route.point]?.done ?? 0 : 0;
}

/** Espera a que el avance guardado llegue a esos retos resueltos. */
async function waitForSolved(page, count) {
	let files = [];
	for (let attempt = 0; attempt < 30; attempt++) {
		files = await readStorage(page);
		if (solvedIn(files) >= count) break;
		await wait(500);
	}
	return files;
}

async function newContext(browser) {
	const context = await browser.newContext({ viewport: { width: route.width, height: route.height }, hasTouch: true, deviceScaleFactor: 1 });
	await context.addInitScript(silence);
	return context;
}

async function open(context, site, label) {
	const page = await context.newPage();
	page.on('pageerror', (error) => check(false, `${label}: error en la página: ${error.message}`));
	page.on('console', (message) => {
		if (message.type() === 'error' && /SCRIPT ERROR|USER ERROR|^ERROR:|RuntimeError|abort/i.test(message.text())) {
			check(false, `${label}: error del juego: ${message.text().slice(0, 300)}`);
		}
	});
	const start = Date.now();
	// Sin conexión, Playwright puede dar por fallida una página que el service worker sí entregó.
	await page.goto(site.url, { waitUntil: 'commit', timeout: LOAD_MS }).catch((error) => console.log(`  aviso ${error.message.split('\n')[0]}`));
	// La pantalla de carga se quita cuando arranca el juego (web/pagina-juego.html).
	const loaded = await page.waitForFunction(() => document.getElementById('canvas') && !document.getElementById('status'), null, { timeout: LOAD_MS })
		.then(() => true, () => false);
	await wait(TAP_PAUSE_MS);
	await page.screenshot({ path: join(SHOTS, `${label}.png`) });
	check(loaded, `${label}: el juego abre (${((Date.now() - start) / 1000).toFixed(1)} s)`);
	return page;
}

async function play(page, steps, label) {
	for (const [index, step] of steps.entries()) {
		await page.touchscreen.tap(step.x, step.y);
		await wait(TAP_PAUSE_MS);
		await page.screenshot({ path: join(SHOTS, `${label}-${String(index + 1).padStart(2, '0')}-${step.screen.toLowerCase()}.png`) });
	}
}

async function downloadPublished() {
	rmSync(PUBLISHED, { recursive: true, force: true });
	mkdirSync(PUBLISHED, { recursive: true });
	for (const file of readdirSync(NEW_BUILD)) {
		const response = await fetch(PUBLISHED_URL + file);
		if (!response.ok) throw new Error(`${response.status} en ${file}`);
		writeFileSync(join(PUBLISHED, file), Buffer.from(await response.arrayBuffer()));
	}
}

const cacheVersion = (folder) => readFileSync(join(folder, 'index.service.worker.js'), 'utf8').match(/CACHE_VERSION = '([^']+)'/)[1];

async function playOffline(context) {
	const label = '2-sin-conexion';
	site.turnOff();
	const page = await open(context, site, label);
	check(solvedIn(await readStorage(page)) === 1, `${label}: el avance sigue ahí`);
	await play(page, route.next_visit, label);
	check(solvedIn(await waitForSolved(page, 2)) === 2, `${label}: se sigue desde el reto 2 y se guarda`);
	await context.close();
}

async function playUpdate(saves) {
	const label = '3-actualizacion';
	check(cacheVersion(PUBLISHED) !== cacheVersion(NEW_BUILD), `${label}: la versión nueva tiene otro número que la publicada`);
	const otherBrowser = await launch();
	const family = await newContext(otherBrowser);
	const home = await serve(PUBLISHED);
	let page = await open(family, home, `${label}-publicada`);
	await writeStorage(page, saves);
	await page.close();
	home.folder = NEW_BUILD;
	const expected = JSON.stringify(JSON.parse(readFileSync(join(NEW_BUILD, 'index.html'), 'utf8').match(/"fileSizes":(\{[^}]*\})/)[1]));
	let openings = 0;
	let isUpdated = false;
	while (!isUpdated && openings < MAX_OPENINGS_TO_UPDATE) {
		openings++;
		page = await open(family, home, `${label}-nueva-${openings}`);
		// La versión que abrió esta página, no la que quedó lista para la próxima.
		const running = await page.evaluate('JSON.stringify(GODOT_CONFIG.fileSizes)');
		const names = await page.evaluate(async () => (await window.caches.keys()).join(' '));
		isUpdated = running === expected && names.includes(cacheVersion(NEW_BUILD));
		if (!isUpdated) {
			await wait(4000);
			await page.close();
		}
	}
	if (check(isUpdated, `${label}: la versión nueva llega al abrir el juego (${openings} veces)`)) {
		await play(page, route.next_visit, label);
		check(solvedIn(await waitForSolved(page, 2)) === 2, `${label}: conserva el avance y se sigue jugando desde el reto 2`);
	}
	await otherBrowser.close();
	home.close();
}

rmSync(SHOTS, { recursive: true, force: true });
mkdirSync(SHOTS, { recursive: true });
const download = ['index.wasm', 'index.pck', 'index.js', 'index.html', 'index.png'].reduce((total, file) =>
	total + brotliCompressSync(readFileSync(join(NEW_BUILD, file)), { params: { [constants.BROTLI_PARAM_QUALITY]: 5 } }).length, 0) / 1e6;
check(download <= MAX_DOWNLOAD_MB, `la descarga pesa ${download.toFixed(1)} MB, máximo ${MAX_DOWNLOAD_MB}`);

const site = await serve(NEW_BUILD);
// Un navegador para cada parte: frena las pestañas que quedan detrás.
const launch = () => playwright[name].launch({
	headless,
	args: name === 'chromium' ? ['--mute-audio', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] : [],
	firefoxUserPrefs: name === 'firefox' ? { 'media.volume_scale': '0.0', 'webgl.force-enabled': true } : undefined,
});
const browser = await launch();
try {
	console.log(`== ${name} ${browser.version()}`);
	const published = skipsPublished ? null : downloadPublished();
	published?.catch(() => {}); // Se informa al esperarla.
	const context = await newContext(browser);
	const page = await open(context, site, '1-primera-visita');
	await play(page, route.first_visit, '1-primera-visita');
	const saves = await waitForSolved(page, 1);
	check(solvedIn(saves) === 1, '1-primera-visita: el primer reto resuelto queda guardado');
	await page.close();
	const offline = playOffline(context);
	// Con ventana, Firefox detiene la que queda tapada: una parte después de la otra.
	if (!headless) await offline;
	await Promise.all([offline, published?.then(() => playUpdate(saves))]);
} catch (error) {
	check(false, `la prueba no pudo terminar: ${error.stack}`);
} finally {
	await browser.close();
	site.close();
	rmSync(PUBLISHED, { recursive: true, force: true });
}
console.log(problems.length ? `Resultado: ${problems.length} fallas` : 'Resultado: TODO PASA');
console.log(`Capturas: ${SHOTS}`);
process.exit(problems.length ? 1 : 0);
