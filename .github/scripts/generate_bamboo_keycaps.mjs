// SPDX-License-Identifier: GPL-3.0-or-later
// Node >= 22.2. Regenerate with node .github/scripts/generate_bamboo_keycaps.mjs
// or pass --check to verify the checked-in assets without writing anything.
import assert from 'node:assert/strict';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { crc32, deflateSync, inflateSync } from 'node:zlib';

const root = new URL('../../themes/backgrounds/nekocat/', import.meta.url);
const width = 64, height = 72;
const radius = 17, lift = 5;
const [x1, x2, y1, y2] = [24, 40, 28, 44]; // Only stretch straight edges.
const palettes = {
  dark: {
    zj: ['545454', '87888d'], gn: ['3a3a3a', '595c5c'],
    zjh: ['3a3a3a'], gnh: ['545454'], ztl: ['3a3a3a', '4c4e4e'],
  },
  light: {
    zj: ['fdfdfd', '87888d'], gn: ['b4b8c1', '898a8f'],
    zjh: ['b4b8c1'], gnh: ['fdfdfd'], ztl: ['fdfdfd', 'b4b8c1'],
    hc: ['3266a0', '545454'], hch: ['545454'],
  },
};

// Signed distance to a rounded key face in image pixels.
function distance(x, y, inset, upper, lower, r) {
  const dx = Math.max(inset + r - x, x - (width - inset - r), 0);
  const dy = Math.max(upper + r - y, y - (lower - r), 0);
  return Math.sqrt(dx * dx + dy * dy) - r;
}

function render(bar, inset, faceHex, edgeHex) {
  const face = Buffer.from(faceHex, 'hex');
  const edge = edgeHex && Buffer.from(edgeHex, 'hex');
  const stride = 1 + width * 4; // PNG filter byte 0, then straight RGBA.
  const pixels = Buffer.alloc(height * stride);
  const bottom = height - inset - 1 - (edge ? lift : 0);
  for (let y = 0; y < height; y++) {
    if (bar) {
      // Two-pixel rule and a transparent gap below the candidate bar.
      if (y < height - 2) {
        const color = y < height - 4 ? face : edge;
        pixels.fill(Buffer.from([...color, 255]), y * stride + 1, (y + 1) * stride);
      }
      continue;
    }
    for (let x = 0; x < width; x++) {
      const u = x + 0.5, v = y + 0.5;
      const d = distance(u, v, inset, inset, bottom, radius);
      const coverage = Math.max(0, Math.min(1, 0.5 - d));
      // A soft rim falls away below the face. A press keeps the top fixed
      // and replaces the rim with the full-height pressed face.
      let rim = 0;
      if (edge && coverage < 1) {
        const offset = distance(u, v - 3.5, inset, inset, bottom, radius);
        const t = Math.max(0, Math.min(1, 0.5 - offset / 5));
        rim = (1 - coverage) * t * t * (3 - 2 * t);
      }
      const alpha = coverage + rim;
      if (alpha === 0) continue;
      const at = y * stride + 1 + x * 4;
      for (let c = 0; c < 3; c++) {
        const rgb = face[c] * coverage + (rim ? edge[c] * rim : 0);
        pixels[at + c] = Math.round(rgb / alpha);
      }
      pixels[at + 3] = Math.round(alpha * 255);
    }
  }
  // Uniform strips keep the rim seamless even on wide space bars.
  for (let y = 0; y < height; y++) {
    const row = y * stride + 1;
    for (let x = x1 + 1; x < x2; x++) {
      assert.equal(pixels.readUInt32BE(row + 4 * x), pixels.readUInt32BE(row + 4 * x1));
    }
    if (y > y1 && y < y2) {
      assert(pixels.subarray(row, row + stride - 1)
        .equals(pixels.subarray(y1 * stride + 1, (y1 + 1) * stride)));
    }
  }
  return pixels;
}

function words(...values) {
  const data = Buffer.alloc(values.length * 4);
  values.forEach((n, i) => data.writeUInt32BE(n, i * 4));
  return data;
}

// Compiled Android Res_png_9patch, without a source image's marker border.
// Offsets are little endian, padding and division coordinates big endian.
function ninePatch(bar, inset) {
  const header = Buffer.alloc(32);
  header.set([0, 2, 2, 9]); // serialized, two divs per axis, nine regions
  header.writeUInt32LE(32, 4);
  header.writeUInt32LE(40, 8);
  if (!bar) header.set(words(inset, inset, inset, inset + 1), 12);
  header.writeUInt32LE(48, 28);
  return Buffer.concat([header, words(x1, x2, y1, y2), words(...Array(9).fill(1))]); // NO_COLOR
}

const signature = Buffer.from('89504e470d0a1a0a', 'hex');
const ihdr = Buffer.concat([words(width, height), Buffer.from([8, 6, 0, 0, 0])]);
function chunk(type, data) {
  const body = Buffer.concat([Buffer.from(type), data]);
  return Buffer.concat([words(data.length), body, words(crc32(body))]);
}

function encode(patch, pixels) {
  return Buffer.concat([signature, chunk('IHDR', ihdr), chunk('npTc', patch),
    chunk('IDAT', deflateSync(pixels, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}

function verify(png, patch, pixels) {
  assert(png.subarray(0, 8).equals(signature));
  let offset = 8;
  for (const [type, expected] of [['IHDR', ihdr], ['npTc', patch], ['IDAT', pixels], ['IEND', Buffer.alloc(0)]]) {
    const end = offset + 8 + png.readUInt32BE(offset);
    assert.equal(png.toString('ascii', offset + 4, offset + 8), type);
    assert.equal(png.readUInt32BE(end), crc32(png.subarray(offset + 4, end)), type + ' CRC');
    const data = png.subarray(offset + 8, end);
    // Different zlib releases may encode identical pixel data differently.
    assert((type === 'IDAT' ? inflateSync(data) : data).equals(expected), type + ' content');
    offset = end + 4;
  }
  assert.equal(offset, png.length);
}

const check = process.argv[2] === '--check';
assert(process.argv.length === (check ? 3 : 2), 'expected only optional --check');
let count = 0;
for (const [scheme, assets] of Object.entries(palettes)) {
  const folder = new URL(scheme + '/', root);
  const inset = scheme === 'dark' ? 5 : 4;
  if (!check) mkdirSync(folder, { recursive: true });
  for (const [name, colors] of Object.entries(assets)) {
    const file = new URL(name + '.9.png', folder);
    const bar = name === 'ztl';
    const pixels = render(bar, inset, ...colors);
    const patch = ninePatch(bar, inset);
    if (!check) writeFileSync(file, encode(patch, pixels));
    verify(readFileSync(file), patch, pixels);
    count++;
  }
}
console.log('Verified ' + count + ' compiled BambooIME nine-patches.');
