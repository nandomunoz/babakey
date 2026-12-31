// Lo carga web/shell.html antes que el motor. Se copia junto a index.html al exportar.

// --- Pantalla completa: el navegador solo la permite dentro de un toque o clic.
window.babakeyFs = {
	want: false,
	supported: !!document.fullscreenEnabled,
	set(on) {
		this.want = on;
		if (on) this.enter();
		else if (document.fullscreenElement) document.exitFullscreen();
	},
	enter() {
		if (this.supported && !document.fullscreenElement) {
			document.documentElement.requestFullscreen({ navigationUI: 'hide' }).catch(() => {});
		}
	},
};
addEventListener('pointerup', () => { if (babakeyFs.want) babakeyFs.enter(); }, true);

// --- Rendimiento. Godot consulta en cada fotograma SCISSOR_TEST y el framebuffer activo.
// Cada consulta obliga a esperar a la GPU (~10 ms por fotograma en una tablet lenta),
// así que se lleva la cuenta aquí y se responde sin preguntar al driver.
(() => {
	if (!window.WebGL2RenderingContext) return;
	const gl = WebGL2RenderingContext.prototype;
	const SCISSOR_TEST = 0x0C11, FRAMEBUFFER = 0x8D40, DRAW_FRAMEBUFFER = 0x8CA9, DRAW_FRAMEBUFFER_BINDING = 0x8CA6;
	const states = new WeakMap();
	const state = (ctx) => {
		let s = states.get(ctx);
		if (!s) {
			states.set(ctx, s = { scissor: false, fb: null });
			ctx.canvas?.addEventListener('webglcontextlost', () => { s.scissor = false; s.fb = null; });
		}
		return s;
	};
	const wrap = (name, before) => {
		const original = gl[name];
		gl[name] = function (a, b) {
			before(state(this), a, b);
			return original.call(this, a, b);
		};
	};
	wrap('enable', (s, cap) => { if (cap === SCISSOR_TEST) s.scissor = true; });
	wrap('disable', (s, cap) => { if (cap === SCISSOR_TEST) s.scissor = false; });
	wrap('bindFramebuffer', (s, target, fb) => { if (target === FRAMEBUFFER || target === DRAW_FRAMEBUFFER) s.fb = fb; });
	wrap('deleteFramebuffer', (s, fb) => { if (fb && s.fb === fb) s.fb = null; });
	const getParameter = gl.getParameter;
	gl.getParameter = function (name) {
		if (name === SCISSOR_TEST) return state(this).scissor;
		if (name === DRAW_FRAMEBUFFER_BINDING) return state(this).fb;
		return getParameter.call(this, name);
	};
})();

// Godot reenvía el volumen de cada canal en cada fotograma aunque no cambie, y cada envío
// bloquea el hilo de audio. Se descartan los repetidos.
(() => {
	const value = window.AudioParam && Object.getOwnPropertyDescriptor(AudioParam.prototype, 'value');
	if (!value?.set) return;
	const last = new WeakMap();
	Object.defineProperty(AudioParam.prototype, 'value', {
		...value,
		set(v) {
			if (last.get(this) === v) return;
			last.set(this, v);
			value.set.call(this, v);
		},
	});
	for (const name of ['setValueAtTime', 'setTargetAtTime', 'linearRampToValueAtTime', 'exponentialRampToValueAtTime', 'setValueCurveAtTime', 'cancelScheduledValues', 'cancelAndHoldAtTime']) {
		const original = AudioParam.prototype[name];
		if (original) AudioParam.prototype[name] = function (...args) { last.delete(this); return original.apply(this, args); };
	}
})();

// Calidad automática (scripts/managers/web_quality.gd): media resolución, sin bajar de 1x.
// Godot relee devicePixelRatio en cada fotograma y reajusta el lienzo.
(() => {
	const real = Object.getOwnPropertyDescriptor(window, 'devicePixelRatio')?.get;
	if (!real) return;
	let low = false;
	Object.defineProperty(window, 'devicePixelRatio', {
		configurable: true,
		get() {
			const dpr = real.call(window) || 1;
			return low ? Math.min(dpr, Math.max(1, dpr / 2)) : dpr;
		},
	});
	window.babakeyLowRes = (on) => { low = on; };
})();
