const fs = require('fs');
const path = require('path');
const cp = require('child_process');

const repoRoot = path.resolve(__dirname, '..');
const tmpDir = path.join(repoRoot, 'tools', '.tmp');
const remoteLayout = '/data/local/tmp/codex_layout.json';
const remoteScreen = '/data/local/tmp/codex_screen.jpeg';
const DEFAULT_RETRY_COUNT = 4;

function resolveHdcPath() {
  const candidates = [
    process.env.HDC_PATH,
    'hdc'
  ].filter(Boolean);

  for (const candidate of candidates) {
    try {
      const result = cp.spawnSync(candidate, ['-v'], { encoding: 'utf8' });
      if (!result.error) {
        return candidate;
      }
    } catch (error) {
    }
  }

  throw new Error('Unable to locate hdc. Set HDC_PATH or add hdc to PATH.');
}

const hdc = resolveHdcPath();

function runHdc(args, options = {}) {
  const result = cp.spawnSync(hdc, args, {
    encoding: 'utf8',
    ...options,
  });
  if (result.error) {
    throw result.error;
  }
  return {
    status: result.status,
    stdout: result.stdout || '',
    stderr: result.stderr || '',
  };
}

function ensureTmpDir() {
  fs.mkdirSync(tmpDir, { recursive: true });
}

function shell(command) {
  return runHdc(['shell', command]);
}

function sleep(ms) {
  Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);
}

function startApp(bundleName, abilityName) {
  return shell(`aa start -a ${abilityName} -b ${bundleName}`);
}

function dumpLayout() {
  ensureTmpDir();
  let lastError = '';
  for (let attempt = 0; attempt < DEFAULT_RETRY_COUNT; attempt++) {
    const dumpResult = shell(`uitest dumpLayout -p ${remoteLayout}`);
    if (dumpResult.status !== 0) {
      lastError = `dumpLayout failed: ${dumpResult.stdout}${dumpResult.stderr}`;
      sleep(400);
      continue;
    }
    const catResult = shell(`cat ${remoteLayout}`);
    if (catResult.status === 0 && catResult.stdout.trim()) {
      const localPath = path.join(tmpDir, 'layout.json');
      fs.writeFileSync(localPath, catResult.stdout, 'utf8');
      return JSON.parse(catResult.stdout);
    }
    lastError = `cat layout failed: ${catResult.stdout}${catResult.stderr}`;
    sleep(400);
  }
  throw new Error(lastError || 'dumpLayout failed after retries');
}

function snapshot() {
  ensureTmpDir();
  const snapResult = shell(`snapshot_display -f ${remoteScreen}`);
  if (snapResult.status !== 0) {
    throw new Error(`snapshot failed: ${snapResult.stdout}${snapResult.stderr}`);
  }
  const localPath = path.join(tmpDir, 'screen.jpeg');
  const recvResult = runHdc(['file', 'recv', remoteScreen, localPath]);
  if (recvResult.status !== 0) {
    throw new Error(`recv screenshot failed: ${recvResult.stdout}${recvResult.stderr}`);
  }
  return localPath;
}

function findNodeByText(root, text) {
  const queue = [root];
  while (queue.length > 0) {
    const node = queue.shift();
    const attrs = node.attributes || {};
    if (attrs.text === text || attrs.originalText === text) {
      return node;
    }
    const children = Array.isArray(node.children) ? node.children : [];
    for (const child of children) {
      queue.push(child);
    }
  }
  return null;
}

function parseBounds(boundsText) {
  const match = /^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$/.exec(boundsText || '');
  if (!match) {
    throw new Error(`invalid bounds: ${boundsText}`);
  }
  const left = Number(match[1]);
  const top = Number(match[2]);
  const right = Number(match[3]);
  const bottom = Number(match[4]);
  return {
    left,
    top,
    right,
    bottom,
    x: Math.floor((left + right) / 2),
    y: Math.floor((top + bottom) / 2),
  };
}

function click(x, y) {
  return shell(`uitest uiInput click ${x} ${y}`);
}

function clickBounds(boundsText) {
  const point = parseBounds(boundsText);
  const result = click(point.x, point.y);
  if (result.status !== 0) {
    throw new Error(`click failed: ${result.stdout}${result.stderr}`);
  }
  return point;
}

function clickText(text) {
  const layout = dumpLayout();
  const node = findNodeByText(layout, text);
  if (!node) {
    throw new Error(`text not found: ${text}`);
  }
  const point = parseBounds(node.attributes.bounds);
  const result = click(point.x, point.y);
  if (result.status !== 0) {
    throw new Error(`click failed: ${result.stdout}${result.stderr}`);
  }
  return {
    text,
    point,
  };
}

function findClickableNodes(layout) {
  const queue = [layout];
  const nodes = [];
  while (queue.length > 0) {
    const node = queue.shift();
    const attrs = node.attributes || {};
    if (attrs.clickable === 'true' && attrs.bounds) {
      nodes.push({
        text: attrs.text || attrs.originalText || '',
        type: attrs.type || '',
        bounds: attrs.bounds,
        id: attrs.id || '',
        key: attrs.key || '',
      });
    }
    const children = Array.isArray(node.children) ? node.children : [];
    for (const child of children) {
      queue.push(child);
    }
  }
  return nodes;
}

function currentAbilityDump() {
  return shell("hidumper -s AbilityManagerService -a '-a'");
}

function main() {
  const [action, ...rest] = process.argv.slice(2);
  try {
    if (action === 'start-app') {
      const [bundleName, abilityName] = rest;
      const result = startApp(bundleName, abilityName);
      process.stdout.write(result.stdout);
      return;
    }
    if (action === 'dump-layout') {
      const layout = dumpLayout();
      process.stdout.write(JSON.stringify(layout, null, 2));
      return;
    }
    if (action === 'snapshot') {
      process.stdout.write(snapshot());
      return;
    }
    if (action === 'click-text') {
      const targetText = rest.join(' ');
      const result = clickText(targetText);
      process.stdout.write(JSON.stringify(result, null, 2));
      return;
    }
    if (action === 'click-bounds') {
      const boundsText = rest.join(' ');
      const point = clickBounds(boundsText);
      process.stdout.write(JSON.stringify(point, null, 2));
      return;
    }
    if (action === 'list-clickables') {
      const layout = dumpLayout();
      process.stdout.write(JSON.stringify(findClickableNodes(layout), null, 2));
      return;
    }
    if (action === 'current-ability') {
      const result = currentAbilityDump();
      process.stdout.write(result.stdout);
      return;
    }

    process.stdout.write(
      'usage: node tools/emulator_ui_probe.js <start-app|dump-layout|snapshot|click-text|click-bounds|list-clickables|current-ability> ...\n'
    );
  } catch (error) {
    process.stderr.write(`${error.message}\n`);
    process.exit(1);
  }
}

main();
