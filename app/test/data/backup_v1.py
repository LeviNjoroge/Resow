"""Makes backup_v1.resow without any of Resow's code, only from the description
in docs/decisions/0009-backup-and-lock.md. It keeps version 1 honest: if the test
that opens the file fails, the backups that people already have no longer open.

    python3 test/data/backup_v1.py     (needs the `cryptography` package)
"""

import hashlib
import hmac
import struct
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import ChaCha20Poly1305
from cryptography.hazmat.primitives.kdf.argon2 import Argon2id

PASSPHRASE = b"correct horse battery staple"
CONTENT = b"Made without Resow. " * 20000
MEMORY, PASSES, CHUNK = 65536, 3, 256 * 1024
SALT, PREFIX = bytes(range(16)), bytes(range(100, 116))


def hchacha20(key, nonce):
    s = list(struct.unpack("<16I", b"expand 32-byte k" + key + nonce))

    def quarter(a, b, c, d):
        for x, y, z, turn in ((a, b, d, 16), (c, d, b, 12), (a, b, d, 8), (c, d, b, 7)):
            s[x] = (s[x] + s[y]) & 0xFFFFFFFF
            v = s[z] ^ s[x]
            s[z] = ((v << turn) | (v >> (32 - turn))) & 0xFFFFFFFF

    for _ in range(10):
        for i in range(4):
            quarter(i, 4 + i, 8 + i, 12 + i)
        for i in range(4):
            quarter(i, 4 + (i + 1) % 4, 8 + (i + 2) % 4, 12 + (i + 3) % 4)
    return struct.pack("<8I", *s[:4], *s[12:])


header = b"RESOWBAK" + struct.pack(">HBBIII", 1, 1, 1, MEMORY, PASSES, 1)
header += SALT + PREFIX + struct.pack(">I", CHUNK)
assert len(header) == 60

both = Argon2id(salt=SALT, length=64, iterations=PASSES, lanes=1, memory_cost=MEMORY).derive(PASSPHRASE)
key, mac_key = both[:32], both[32:]
out = header + hmac.new(mac_key, header, hashlib.sha256).digest()

chunks = [CONTENT[i : i + CHUNK] for i in range(0, len(CONTENT), CHUNK)]
for i, chunk in enumerate(chunks):
    nonce = PREFIX + i.to_bytes(7, "big") + bytes([i == len(chunks) - 1])
    cipher = ChaCha20Poly1305(hchacha20(key, nonce[:16]))
    out += cipher.encrypt(b"\0" * 4 + nonce[16:], chunk, header)

Path(__file__).with_suffix(".resow").write_bytes(out)
