# ed25519-pokos-program

Post-quantum proof of knowledge of the seed behind an Ed25519 public key (POKOS), and the
Solana program that will verify it on chain.

## Layout

| Crate | Role |
| --- | --- |
| `prover/` | The prover and an off-chain verifier of the proof (`solana-ed25519-pokos-prover`).  See its README. |
| `interface/` | Instructions, account state, errors, and client-side instruction builders of the program. |
| `program/` | The on-chain processor.  A placeholder. |
| `verifier/` | The staged `no_std` verifier that the program runs.  A placeholder. |

## Development

```
make ci        # format, lint, docs, feature powerset, SBF build and tests of every package
make test-prover-default-settings   # the prover under the real proof settings, about 6 GB
make audit
make spellcheck
```

CI is the reusable workflow of `solana-program/actions` (`.github/workflows/main.yml`), which
calls the targets of the `Makefile`: `format-check-<package>`, `clippy-<package>`,
`build-doc-<package>`, `powerset-<package>`, `build-sbf-<package>`, `test-<package>`,
`check-no-std-alloc-<package>`, `audit` and `spellcheck`.  A package is named by its
directory.  The nightly toolchain of the format, lint and doc checks, and the Solana CLI
version, are set at the top of the `Makefile`.  Tests run with `--release`.  Words the
spellcheck does not know go to `scripts/pokos.dic`.

The program is not audited.
