const canvas = document.querySelector('#bevy');
const loading = document.querySelector('#loading');
canvas.addEventListener('contextmenu', event => event.preventDefault());

try {
  if (!window.WebAssembly || !window.DecompressionStream || !window.WebGL2RenderingContext) {
    throw new Error('This game needs a recent browser with WebGL 2 enabled.');
  }
  const { default: init } = await import('./charon.js');
  const response = await fetch('./game.bin');
  if (!response.ok) throw new Error('Game download failed');
  const bytes = response.body.pipeThrough(new DecompressionStream('gzip'));
  try {
    await init(new Response(bytes, { headers: { 'Content-Type': 'application/wasm' } }));
  } catch (error) {
    // winit 0.28 uses this exception to leave Rust's event loop in the browser.
    if (!error.message?.startsWith('Using exceptions for control flow,')) throw error;
  }
  // wgpu 0.17 detaches eight color targets even on GPUs with fewer slots.
  const gl = canvas.getContext('webgl2');
  if (!gl) throw new Error('This game needs WebGL 2 enabled.');
  const limit = gl.getParameter(gl.MAX_COLOR_ATTACHMENTS);
  if (limit < 8) {
    const attach = gl.framebufferTexture2D.bind(gl);
    gl.framebufferTexture2D = (target, slot, type, texture, level) => {
      if (texture == null && slot >= gl.COLOR_ATTACHMENT0 + limit && slot < gl.COLOR_ATTACHMENT0 + 8) return;
      attach(target, slot, type, texture, level);
    };
  }
  loading.remove();
  canvas.focus();
} catch (error) {
  console.error(error);
  loading.querySelector('.loader').remove();
  loading.querySelector('h1').textContent = error.message?.startsWith('This game needs')
    ? error.message
    : 'The game couldn’t start. Reload the page to try again.';
}
