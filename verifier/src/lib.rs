//! The `no_std` verifier of Ed25519 POKOS proofs, built to run on chain.
//!
//! This is what the staged verifier is made of: the configuration of the proof system
//! ([`config`], [`hash`], [`challenger`], [`gate`]) and the extension field arithmetic that
//! is cheap on SBF ([`raw`], [`raw_air`]).

#![no_std]
extern crate alloc;

pub mod challenger;
pub mod config;
pub mod gate;
pub mod hash;
pub mod raw;
pub mod raw_air;
