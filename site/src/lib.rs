//! The live demo of X_eTaL-FBP: the libraries embedded at build time
//! (build.rs), served to xetal-play from a store in memory, so a
//! program's `u_se<` finds them in the browser.

pub mod render;
pub mod store;

/// A library as the site shows it.
pub struct Library {
    pub name: &'static str,
    pub summary: &'static str,
    pub alias: &'static str,
    pub source: &'static str,
    /// Its macro library (`Name.xtlm`), empty when it has none.
    pub macros: &'static str,
    /// Its reference page, rendered to HTML.
    pub docs: &'static str,
    /// `xetal type` of it, as its tests pin.
    pub types: &'static str,
    pub demos: &'static [Demo],
}

/// A demo program and its recorded output (tests/demo-NAME.out).
pub struct Demo {
    pub name: &'static str,
    pub source: &'static str,
    pub expected: &'static str,
}

include!(concat!(env!("OUT_DIR"), "/catalog.rs"));

/// The libraries in the order they build on each other, as the README
/// lists them (a test requires every library to be here once).
pub const ORDER: &[&str] = &["Connections", "Packets", "Networks", "Scheduler", "Components", "Records", "Explorer"];

/// The library named `name`.
pub fn library(name: &str) -> Option<&'static Library> {
    LIBRARIES.iter().find(|l| l.name == name)
}

/// The libraries in ORDER, then any not named there.
pub fn ordered() -> Vec<&'static Library> {
    let mut v: Vec<&'static Library> = ORDER.iter().filter_map(|n| library(n)).collect();
    v.extend(LIBRARIES.iter().filter(|l| !ORDER.contains(&l.name)));
    v
}
