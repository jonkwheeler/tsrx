---
'@tsrx/vue': minor
'@tsrx/vite-plugin-vue': minor
'@tsrx/rspack-plugin-vue': minor
'@tsrx/bun-plugin-vue': minor
---

The Vite and Rspack plugins, and `Bun.build()` with the Bun plugin, now install
Vue's `vaporInteropPlugin` on apps made with `createVaporSSRApp`, as they
already did on `createVaporApp`. A page that hydrated a `@try` with `@pending`
had no interop, so Vue mounted the `Suspense` that `@pending` renders as a
Vapor component with no setup: it warned `Vapor component setup() returned
non-block value`, and the body never updated after hydration.

Migration: with interop, Vue mounts a root component that isn't marked as a
Vapor one (a plain function, rather than one made with `defineVaporComponent`
or a TSRX component) as a VDOM component, which fails to mount, as it already
did with `createVaporApp`. Wrap such a root in `defineVaporComponent` before
passing it to `createVaporSSRApp`, or call `Vue.createVaporSSRApp` through a
namespace import, which the plugins leave alone, and install the interop
plugin yourself if the app renders `@pending`.
