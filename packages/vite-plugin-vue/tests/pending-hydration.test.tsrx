import { createVaporSSRApp, ref } from 'vue';

// `try-ssr.test.js` renders this markup for a `@try` with `@pending` and
// `@catch`: the server waits for the body and renders it. A page that hydrates
// it renders the `Suspense` through Vue's interop plugin, which the TSRX
// plugin installs on `createVaporSSRApp` as on `createVaporApp`.

const count = ref(1);

function PendingWithCatch() @{
	<div>
		@try {
			<p class="body">{'count ' + count.value}</p>
		} @pending {
			<i class="wait">{'wait'}</i>
		} @catch (err) {
			<b class="caught">{String(err)}</b>
		}
	</div>
}

describe('tsrx-vue hydrating a @try with @pending', () => {
	it('hydrates the body the server rendered, then follows', async () => {
		count.value = 1;
		container.innerHTML = '<div><p class="body">count 1</p></div>';
		const server_node = container.querySelector('.body');
		const errors: unknown[] = [];
		const warnings: string[] = [];
		const app = createVaporSSRApp(PendingWithCatch);
		app.config.errorHandler = (error) => {
			errors.push(error);
		};
		app.config.warnHandler = (message) => {
			warnings.push(message);
		};
		try {
			app.mount(container);
			await flush();
			expect(container.querySelector('.body')).toBe(server_node);
			count.value = 2;
			await flush();
			expect(container.querySelector('.body')).toBe(server_node);
			expect(container.innerHTML.replace(/<!--[^]*?-->/g, '')).toBe(
				'<div><p class="body">count 2</p></div>',
			);
			expect(errors).toEqual([]);
			expect(warnings).toEqual([]);
		} finally {
			app.unmount();
		}
	});
});
