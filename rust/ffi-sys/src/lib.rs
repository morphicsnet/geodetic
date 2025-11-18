// ffi-sys placeholder crate for Universal Geodetic Kernel v0.1
// Provides a linkable library for workspace completeness.
// Replaced in later phases by actual FFI bindings (if needed).

#![allow(dead_code)]
#![allow(unused_imports)]
#![allow(unused_variables)]

pub mod placeholder {
    /// No-op function to ensure the crate builds as a library.
    pub fn _ffi_sys_placeholder() -> bool {
        true
    }
}