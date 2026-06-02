"""Generate a persistent RS256 keypair for JWT signing.

Usage:  python scripts/gen_jwt_keys.py   (writes to ./keys/, matching .env paths)
In dev, if keys are absent the app auto-generates an ephemeral pair (see core/security.py).
"""
from __future__ import annotations

from pathlib import Path

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa

OUT = Path("keys")
OUT.mkdir(exist_ok=True)

key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
(OUT / "jwt_rs256_private.pem").write_bytes(
    key.private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    )
)
(OUT / "jwt_rs256_public.pem").write_bytes(
    key.public_key().public_bytes(
        serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo
    )
)
print("Wrote keys/jwt_rs256_private.pem and keys/jwt_rs256_public.pem")
