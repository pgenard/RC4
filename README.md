# RC4 Stream Cipher Basic Verilog Implementation in Less Than 200 LoCs.

## About

This **RC4** Crypto-Accelerator is implemented using a FSM in its **128-bits** key version.
It takes **64-bits** plaintext and returns **64-bits** ciphertext.

Help has been given from the **rc4.py** to dump internal states of this **RC4** cryptosystem.

This implementation has been tested in simulation only, with several test vectors.
It can easily be converted to more complete versions (different plaintext lengths for instance).

## Verilator Testbench

```bash
make clean
```

```bash
make build
```

### Waveforms

```bash
make waves
```

## Test Vectors
| K                                  | P                  | C                  |
| :--------------------------------: | :----------------: | :----------------: |
| 0x0123456789abcdef0123456789abcdef | 0x0123456789abcdef | 0x75b7878099e0c596 |
| 0x0123456789abcdef0123456789abcdef | 0x0000000000000000 | 0x7494c2e7104b0879 |

## Author
**Pierre GENARD**

