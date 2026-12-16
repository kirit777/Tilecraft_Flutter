import 'dart:io';
import 'dart:typed_data';

List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xffffffff;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xff] ^ (c >>> 8);
  }
  return c ^ 0xffffffff;
}

List<int> _chunk(String type, List<int> data) {
  final out = BytesBuilder();
  final len = ByteData(4)..setUint32(0, data.length);
  out.add(len.buffer.asUint8List());
  final body = <int>[...type.codeUnits, ...data];
  out.add(body);
  final crc = ByteData(4)..setUint32(0, _crc32(body));
  out.add(crc.buffer.asUint8List());
  return out.toBytes();
}

Uint8List _encodePng(int w, int h, Uint8List rgba) {
  final raw = BytesBuilder();
  for (var y = 0; y < h; y++) {
    raw.addByte(0);
    raw.add(rgba.sublist(y * w * 4, (y + 1) * w * 4));
  }
  final compressed = zlib.encode(raw.toBytes());
  final ihdr = ByteData(13)
    ..setUint32(0, w)
    ..setUint32(4, h)
    ..setUint8(8, 8)
    ..setUint8(9, 6)
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);

  final png = BytesBuilder();
  png.add([137, 80, 78, 71, 13, 10, 26, 10]);
  png.add(_chunk('IHDR', ihdr.buffer.asUint8List()));
  png.add(_chunk('IDAT', compressed));
  png.add(_chunk('IEND', []));
  return png.toBytes();
}

void _fillRect(
  Uint8List buf,
  int w,
  int h,
  int x0,
  int y0,
  int rw,
  int rh,
  int r,
  int g,
  int b, {
  int radius = 0,
}) {
  final x1 = (x0 + rw).clamp(0, w);
  final y1 = (y0 + rh).clamp(0, h);
  for (var y = y0.clamp(0, h); y < y1; y++) {
    for (var x = x0.clamp(0, w); x < x1; x++) {
      if (radius > 0) {
        final dx = x < x0 + radius
            ? (x0 + radius - x)
            : (x >= x0 + rw - radius ? (x - (x0 + rw - radius - 1)) : 0);
        final dy = y < y0 + radius
            ? (y0 + radius - y)
            : (y >= y0 + rh - radius ? (y - (y0 + rh - radius - 1)) : 0);
        if (dx * dx + dy * dy > radius * radius) continue;
      }
      final i = (y * w + x) * 4;
      buf[i] = r;
      buf[i + 1] = g;
      buf[i + 2] = b;
      buf[i + 3] = 255;
    }
  }
}

void _writeAppIcon() {
  const s = 512;
  final buf = Uint8List(s * s * 4);
  _fillRect(buf, s, s, 0, 0, s, s, 11, 21, 36);
  // Top-left Citrus Lime tile
  _fillRect(buf, s, s, 68, 68, 172, 172, 163, 241, 69, radius: 42);
  // Top-right Crisp White tile
  _fillRect(buf, s, s, 272, 68, 172, 172, 248, 250, 252, radius: 42);
  // Bottom wide Dark Slate bar
  _fillRect(buf, s, s, 68, 272, 376, 172, 24, 38, 60, radius: 42);
  // Lime accent indicator inside bottom bar
  _fillRect(buf, s, s, 354, 336, 44, 44, 163, 241, 69, radius: 22);
  // Clock block bars
  _fillRect(buf, s, s, 112, 338, 168, 40, 232, 240, 248, radius: 14);
  File('assets/images/app_icon.png').writeAsBytesSync(_encodePng(s, s, buf));
}

void _writeIntroCard(String path, int accentR, int accentG, int accentB) {
  const w = 640;
  const h = 440;
  final buf = Uint8List(w * h * 4);
  _fillRect(buf, w, h, 0, 0, w, h, 243, 246, 249);
  _fillRect(buf, w, h, 42, 42, 340, 160, 11, 21, 36, radius: 34);
  _fillRect(buf, w, h, 404, 42, 194, 160, 255, 255, 255, radius: 34);
  _fillRect(buf, w, h, 42, 224, 194, 174, accentR, accentG, accentB, radius: 34);
  _fillRect(buf, w, h, 258, 224, 340, 174, 11, 21, 36, radius: 34);
  File(path).writeAsBytesSync(_encodePng(w, h, buf));
}

void main() {
  _writeAppIcon();
  _writeIntroCard('assets/images/intro_1.png', 163, 241, 69);
  _writeIntroCard('assets/images/intro_2.png', 148, 235, 62);
  _writeIntroCard('assets/images/intro_3.png', 163, 241, 69);
  stdout.writeln('Generated assets/images/app_icon.png and intro_1..3.png');
}
