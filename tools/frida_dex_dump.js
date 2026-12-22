// TSIG Frida agent: scan process memory for DEX images and send them to the host.
// Avoids frida-dexdump's libdl/module lookup on older Android images.
setImmediate(function () {
  var seen = {};
  var idx = 0;
  var protections = ['r--', 'rw-'];
  var total = 0;

  function isDexMagic(addr) {
    try {
      var b4 = addr.add(4).readU8();
      var b5 = addr.add(5).readU8();
      if (b4 !== 0x30) return false; // '0'
      return [0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x41].indexOf(b5) >= 0;
    } catch (e) {
      return false;
    }
  }

  protections.forEach(function (prot) {
    var ranges;
    try {
      ranges = Process.enumerateRanges(prot);
    } catch (e) {
      send({type: 'err', msg: 'enumerateRanges ' + prot + ': ' + e});
      return;
    }
    ranges.forEach(function (range) {
      total++;
      if (range.size < 0x1000 || range.size > 192 * 1024 * 1024) return;
      var matches;
      try {
        matches = Memory.scanSync(range.base, range.size, '64 65 78 0A 30');
      } catch (e) {
        return;
      }
      for (var i = 0; i < matches.length; i++) {
        var addr = matches[i].address;
        if (!isDexMagic(addr)) continue;
        var size;
        try {
          size = addr.add(0x20).readU32();
        } catch (e) {
          continue;
        }
        if (size < 0x1000 || size > 96 * 1024 * 1024) continue;
        try {
          if (addr.add(size).compare(range.base.add(range.size)) > 0) continue;
        } catch (e) {
          continue;
        }
        var key = addr.toString() + ':' + size;
        if (seen[key]) continue;
        seen[key] = true;
        idx++;
        var name = 'mem_' + ('000' + idx).slice(-3) + '_' + size + '.dex';
        try {
          var bytes = Memory.readByteArray(addr, size);
          send({type: 'dex', name: name, size: size, addr: addr.toString()}, bytes);
        } catch (e) {
          send({type: 'err', msg: 'read ' + key + ': ' + e});
        }
      }
    });
  });

  send({type: 'done', count: idx, ranges: total});
});
