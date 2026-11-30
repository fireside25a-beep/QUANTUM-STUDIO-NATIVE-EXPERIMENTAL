use anyhow::Result;
use clap::Parser;
use colored::Colorize;
use git_version::git_version;
use log::Level;
use mimalloc::MiMalloc;
use std::io::Write;

use veripb::{args::Args, run_checker};

/// Use [mimalloc](https://github.com/microsoft/mimalloc) to improve allocation performance.
#[global_allocator]
static GLOBAL: MiMalloc = MiMalloc;

/// Main function of the VeriPB tool.
fn main() -> Result<()> {
    println!(
        "Running VeriPB version {}{}",
        env!("CARGO_PKG_VERSION"),
        git_version!(args = ["--tags"], fallback = env!("CARGO_PKG_VERSION"))
            .strip_prefix(env!("CARGO_PKG_VERSION"))
            .unwrap_or("")
    );
    let args = Args::parse();
    env_logger::Builder::new()
        .filter_level(args.log_level_filter())
        .format(|buf, record| {
            let label = match record.level() {
                Level::Error => "Error".red().bold(),
                Level::Warn => "Warning".yellow().bold(),
                Level::Info => "Info".cyan().bold(),
                Level::Debug | Level::Trace => "Debug".bright_black().bold(),
            };
            writeln!(buf, "{label}: {}", record.args())
        })
        .init();
    run_checker(args)
}
