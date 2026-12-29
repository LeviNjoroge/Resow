// The only code that runs on the server, and only for /films/ (wrangler.jsonc). Cloudflare always sends a file whole, but
// an iPhone plays a video only when it can ask for a part of it. It reads nothing about the visitor and logs nothing.
export default {
  async fetch(request, env) {
    const whole = await env.ASSETS.fetch(request.url, { method: request.method });
    const headers = new Headers(whole.headers);
    if (whole.status !== 200) {
      headers.set('Cache-Control', 'no-store'); // or browsers would remember for a year that it isn't there
      return new Response(whole.body, { status: whole.status, headers });
    }
    headers.set('Accept-Ranges', 'bytes');
    const asked = /^bytes=(\d*)-(\d*)$/.exec(request.headers.get('Range') ?? '');
    if (request.method !== 'GET' || !asked || !(asked[1] || asked[2])) return new Response(whole.body, { headers });

    const file = await whole.arrayBuffer();
    const size = file.byteLength;
    // "-500" is the last 500 bytes. "500-" is everything from there.
    const from = asked[1] ? Number(asked[1]) : Math.max(0, size - Number(asked[2]));
    const to = asked[1] && asked[2] ? Math.min(Number(asked[2]), size - 1) : size - 1;
    if (from > to) {
      headers.set('Content-Range', `bytes */${size}`);
      headers.delete('Content-Length');
      return new Response(null, { status: 416, headers });
    }
    headers.set('Content-Range', `bytes ${from}-${to}/${size}`);
    headers.set('Content-Length', String(to - from + 1));
    return new Response(file.slice(from, to + 1), { status: 206, headers });
  },
};
