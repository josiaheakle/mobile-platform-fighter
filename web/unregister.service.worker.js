// Replaces the service worker that earlier builds installed (the offline app mode, now off).
// It takes over at once, deletes the old caches, unregisters itself and reloads open tabs,
// so phones that loaded an old build get the current one.
self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
	event.waitUntil((async () => {
		const keys = await caches.keys();
		await Promise.all(keys.map((key) => caches.delete(key)));
		await self.registration.unregister();
		const windows = await self.clients.matchAll({ type: 'window' });
		windows.forEach((client) => client.navigate(client.url));
	})());
});
