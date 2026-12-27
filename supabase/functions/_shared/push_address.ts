// The push services of the browsers Resow supports: Chrome, Edge, Samsung Internet, Firefox and Safari.
// Anything else is refused, or a stranger could make our server call any address they like.
const services = [
  /^fcm\.googleapis\.com$/,
  /^[a-z0-9-]+\.push\.services\.mozilla\.com$/,
  /^[a-z0-9-]+\.notify\.windows\.com$/,
  /^[a-z0-9-]+\.push\.apple\.com$/,
];

export function isPushAddress(text: unknown): text is string {
  if (typeof text !== 'string' || text.length > 2048 || !URL.canParse(text)) return false;
  const url = new URL(text);
  return url.protocol === 'https:' && !url.port && !url.username && !url.password &&
    services.some((service) => service.test(url.hostname));
}
