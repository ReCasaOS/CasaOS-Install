// ReCasaOS/CasaOS#387 in a real browser: a person changes the address of the box in Settings, is taken to the new
// address, and keeps it or not. The VM sits on a bridge of the runner, so the browser opens its real addresses.
// node walk.mjs <old address> <new address>; writes ./out/*.png and ./out/result.json
import { execSync } from 'node:child_process'
import { mkdirSync, writeFileSync } from 'node:fs'
import { chromium } from 'playwright-core'

const [OLD, NEW] = process.argv.slice(2)
const USER = 'smoke'
const PASS = 'Smoke-test-1'
mkdirSync('out', { recursive: true })
const result = { old: OLD, new: NEW, checks: {}, notes: [], timeline: [] }
const t0 = Date.now()
const at = () => ((Date.now() - t0) / 1000).toFixed(1)
// the trial's code is in the link: never in a log
const clean = s => String(s).replace(/([?&](?:id|code)=)[^&#\s"]+/g, '$1…')
const log = (m) => { const l = `${at()}s ${clean(m)}`; console.log(l); result.timeline.push(l) }
const check = (name, ok, more = '') => { result.checks[name] = !!ok; log(`${ok ? 'PASS' : 'FAIL'} ${name} ${more}`) }
const sleep = ms => new Promise(r => setTimeout(r, ms))
const answers = (ip) => {
	try {
		return execSync(`curl -s -o /dev/null -m 3 -w '%{http_code}' http://${ip}/`).toString() === '200'
	} catch { return false }
}
async function until(what, fn, seconds) {
	const end = Date.now() + seconds * 1000
	while (Date.now() < end) {
		if (await fn()) { log(`${what}: yes`); return true }
		await sleep(1000)
	}
	log(`${what}: not after ${seconds} s`)
	return false
}
async function api(ip, method, path, body, token) {
	const r = await fetch(`http://${ip}${path}`, { method, headers: { 'content-type': 'application/json', ...(token ? { Authorization: token } : {}) }, body: body && JSON.stringify(body), signal: AbortSignal.timeout(20000) })
	return { status: r.status, body: await r.json().catch(() => null) }
}

const status = await api(OLD, 'GET', '/v1/users/status')
await api(OLD, 'POST', '/v1/users/register', { username: USER, password: PASS, key: status.body.data.key })

// as a person's Chrome: without Playwright's automation switch, which also turns off the reload of error pages
const browser = await chromium.launch({ channel: 'chrome', headless: false, ignoreDefaultArgs: ['--enable-automation'] })
const context = await browser.newContext({ viewport: { width: 1360, height: 960 }, deviceScaleFactor: 2, locale: 'en-US', colorScheme: 'dark' })
let page
const shot = async name => page.screenshot({ path: `out/${name}.png`, timeout: 10000 }).catch(e => log(`no picture ${name}: ${e.message.split('\n')[0]}`))
// a picture for the documentation: the window alone, once it stopped moving
async function docShot(name, css) {
	await sleep(1200)
	await page.evaluate(() => document.activeElement?.blur())
	await page.locator(css).first().screenshot({ path: `out/doc-${name}.png`, timeout: 10000 }).catch(e => log(`no picture ${name}: ${e.message.split('\n')[0]}`))
}
async function open(ip) {
	page = await context.newPage()
	page.on('framenavigated', f => f === page.mainFrame() && log(`the page is ${f.url()}`))
	page.on('requestfailed', r => r.isNavigationRequest() && log(`navigation failed: ${r.url()} ${r.failure()?.errorText}`))
	page.on('response', r => /\/network\/ipv4/.test(r.url()) && !/trial\/status/.test(r.url()) && log(`${r.request().method()} ${new URL(r.url()).pathname} ${r.status()}`))
	page.on('pageerror', e => log(`page error: ${e.message}`))
	await page.goto(`http://${ip}/`, { waitUntil: 'domcontentloaded' })
}
async function signIn(ip) {
	const { body } = await api(ip, 'POST', '/v1/users/login', { username: USER, password: PASS })
	await page.evaluate((d) => {
		localStorage.setItem('access_token', d.token.access_token)
		localStorage.setItem('refresh_token', d.token.refresh_token)
		localStorage.setItem('expires_at', d.token.expires_at)
		localStorage.setItem('user', JSON.stringify(d.user))
	}, body.data)
	await page.goto(`http://${ip}/#/`)
	await page.reload({ waitUntil: 'domcontentloaded' })
	await page.locator('.settings-drop').waitFor({ timeout: 60000 })
	await sleep(4000)
	return body.data.token.access_token
}
async function openWindow() {
	await page.keyboard.press('Escape')
	await page.locator('.settings-drop [role=button]').first().click()
	await page.locator('[data-settings-tab=system]').click()
	await page.locator('[data-ip-address-configure]').click()
	await page.locator('[data-na-state], [data-na-reason], [data-na-error]').first().waitFor({ timeout: 30000 })
}
async function change(name) {
	await openWindow()
	await shot(`${name}-1-window`)
	const gateway = `${OLD.split('.').slice(0, 3).join('.')}.1`
	await page.locator('[data-na-static-radio]').check({ force: true })
	const label = await page.locator('label[for=na-address]').innerText()
	check(`${name}: the address field has its own name`, label === 'IPv4 address', label)
	await page.locator('[data-na-address]').fill(NEW)
	await page.locator('[data-na-prefix]').fill('24')
	await page.locator('[data-na-gateway]').fill(gateway)
	await page.locator('[data-na-dns="0"]').fill(gateway)
	if (name === 'keep') await docShot('form', '.network-address')
	await page.locator('[data-na-apply]').click()
	await page.locator('[data-na-confirm]').waitFor()
	await page.locator('[data-na-understood]').click()
	await shot(`${name}-2-confirm`)
	if (name === 'keep') await docShot('warnings', '.network-address')
	await page.locator('[data-na-go]').click()
	await page.locator('[data-na-trial]').waitFor({ timeout: 30000 })
	log('the change is accepted, the countdown runs')
	await shot(`${name}-3-countdown`)
}
// is the person taken to the confirm page, with nothing done by hand for 60 s? else what a reload by hand gives
async function arrive(name) {
	const asked = () => page.locator('[data-nc-ask]').isVisible().catch(() => false)
	const start = Date.now()
	let second = 0
	let auto = false
	while (Date.now() - start < 60000 && !(auto = await asked())) {
		if (++second % 5 === 0) {
			log(`waiting: ${page.url()}, box at old ${answers(OLD)}, at new ${answers(NEW)}`)
			await shot(`${name}-4-wait-${second}`)
		}
		await sleep(1000)
	}
	check(`${name}: taken to the confirm page by itself`, auto, `(${((Date.now() - start) / 1000).toFixed(0)} s)`)
	await shot(`${name}-5-arrived`)
	if (auto) return true
	await page.reload({ waitUntil: 'domcontentloaded' }).catch(e => log(`reload by hand: ${e.message.split('\n')[0]}`))
	const byHand = await until('the confirm page after a reload by hand', asked, 20)
	result.notes.push(`${name}: reload by hand ${byHand ? 'works' : 'does not help'}`)
	await shot(`${name}-5b-reloaded`)
	return byHand
}

async function main() {
	// 1. nobody keeps it: the box comes back by itself
	await open(OLD)
	await signIn(OLD)
	await change('drop')
	if (await arrive('drop')) {
		check('drop: the code is not left in the address bar', !/code=/.test(page.url()))
		check('drop: the page names both addresses', (await page.locator('[data-nc-addresses]').textContent()).includes(OLD))
	}
	check('drop: the box answers at the new address', answers(NEW))
	check('drop: the box goes back by itself', await until('the old address answers', () => answers(OLD), 240))
	await sleep(8000)
	check('drop: the new address is gone', !answers(NEW))
	await shot('drop-6-confirm-page-after')
	const end = await page.locator('[data-nc-panel]').innerText().catch(() => '')
	check('drop: the confirm page tells that the box goes back', /went back to its old address|goes back to .* by itself/.test(end), JSON.stringify(end))
	check('drop: the confirm page no longer offers to keep', !await page.locator('[data-nc-keep]').isVisible())
	await page.close()
	await open(OLD)
	await signIn(OLD)
	await openWindow()
	check('drop: the window tells it went back', await page.locator('[data-na-banner]').isVisible())
	await shot('drop-7-banner')
	await docShot('went-back', '.network-address')
	await page.close()

	// 2. kept from the confirm page
	await open(OLD)
	await signIn(OLD)
	await change('keep')
	if (!await arrive('keep')) return
	await docShot('confirm-page', '[data-nc-panel]')
	await page.locator('[data-nc-keep]').click()
	check('keep: the page says it is kept', await page.locator('[data-nc-kept]').waitFor({ timeout: 20000 }).then(() => true, () => false))
	await shot('keep-6-kept')
	await page.locator('[data-nc-kept] a').click()
	await sleep(4000)
	await shot('keep-7-dashboard-link')
	log(`the link of the dashboard leads to ${page.url()}`)
	log('four minutes, past every timer')
	await sleep(240000)
	check('keep: still at the new address after 4 minutes', answers(NEW))
	check('keep: the old address is gone', !answers(OLD))
	const token = await signIn(NEW)
	await openWindow()
	await shot('keep-8-window-at-new')
	const list = (await api(NEW, 'GET', '/v1/sys/network/ipv4', null, token)).body.data
	const card = list.interfaces.find(i => i.address === NEW)
	check('keep: the box lists the fixed address, no trial left', card?.method === 'static' && list.trial === null, `${card?.manager}`)

	// 3. Go back now, then DHCP again: the address is the router's to give, so the link's end is copied by hand
	await page.close()
	await open(NEW)
	await signIn(NEW)
	const dhcp = async () => {
		await openWindow()
		await page.locator('[data-na-dhcp-radio]').check({ force: true })
		await page.locator('[data-na-apply]').click()
		await page.locator('[data-na-understood]').click()
		await page.locator('[data-na-go]').click()
		await page.locator('[data-na-dhcp]').waitFor({ timeout: 30000 })
	}
	await dhcp()
	await page.locator('[data-na-revert]').click()
	await sleep(15000)
	log(`after Go back now the window says: ${(await page.locator('.network-address .modal-card-body').innerText()).replace(/\s+/g, ' ')}`)
	check('go back now: the box is at the fixed address', await until('the fixed address answers', () => answers(NEW), 60))
	await page.close()
	await open(NEW)
	await signIn(NEW)
	await dhcp()
	const fragment = (await page.locator('[data-na-fragment]').innerText()).trim()
	await page.locator('[data-na-fragment]').evaluate(e => (e.textContent = e.textContent.replace(/id=[^&]*&code=.*/, 'id=…&code=…')))
	await docShot('dhcp', '.network-address')
	const lease = () => execSync("sudo sed -nE 's/.*DHCPACK\\(br387\\) ([0-9.]+) 52:54:00:12:34:56.*/\\1/p' /opt/dm387/dnsmasq.log | tail -1").toString().trim()
	check('dhcp: the box answers at an address of the router', await until('the leased address answers', () => lease() && lease() !== NEW && answers(lease()), 60), lease())
	const back = lease()
	await page.goto(`http://${back}/${fragment}`)
	check('dhcp: the copied end of the link opens the confirm page', await page.locator('[data-nc-ask]').waitFor({ timeout: 20000 }).then(() => true, () => false))
	await page.locator('[data-nc-keep]').click()
	check('dhcp: kept', await page.locator('[data-nc-kept]').waitFor({ timeout: 20000 }).then(() => true, () => false))
	log('four minutes, past every timer')
	await sleep(240000)
	const t2 = (await api(back, 'POST', '/v1/users/login', { username: USER, password: PASS })).body.data.token.access_token
	const l2 = (await api(back, 'GET', '/v1/sys/network/ipv4', null, t2)).body.data
	check('dhcp: the box lists DHCP, no trial left', l2.interfaces.find(i => i.address === back)?.method === 'dhcp' && l2.trial === null)
	check('dhcp: the fixed address is gone', !answers(NEW))
	result.finished = true
}

try {
	await main()
} catch (e) {
	log(`STOPPED: ${e.message}`)
	result.stopped = clean(e.message)
	await shot('stopped')
}
writeFileSync('out/result.json', JSON.stringify(result, null, 1))
await browser.close()
const failed = Object.entries(result.checks).filter(([, ok]) => !ok).map(([n]) => n)
console.log(failed.length || !result.finished ? `NOT GREEN: ${failed.join('; ') || 'it did not finish'}` : `ALL ${Object.keys(result.checks).length} CHECKS PASS`)
process.exit(failed.length || !result.finished ? 1 : 0)
