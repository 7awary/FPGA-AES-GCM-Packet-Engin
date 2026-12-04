from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

key = bytes.fromhex("000102030405060708090a0b0c0d0e0f")
plaintext = bytes.fromhex("00112233445566778899aabbccddeeff")

cipher = Cipher(algorithms.AES(key), modes.ECB())
encryptor = cipher.encryptor()
ciphertext = encryptor.update(plaintext) + encryptor.finalize()

print(f"Key       : {key.hex().upper()}")
print(f"Plaintext : {plaintext.hex().upper()}")
print(f"Ciphertext: {ciphertext.hex().upper()}")
