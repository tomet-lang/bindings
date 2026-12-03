//! Writes what the bindings publish besides code, from the Rust types: the JSON Schemas
//! (`schema/`) and the TypeScript declarations of `@tomet/wasm` (`js/ast.d.ts`,
//! `js/binding.d.ts`). Run by `just docs`; `just docs-check` runs it with `--check`.
//!
//! Moved from `tomet spec schema` and `tomet spec typescript` (tomet `27f19852`) with the bindings.

mod schema;
mod typescript;

use std::fs;
use std::path::{Path, PathBuf};

use clap::{Parser, Subcommand};

#[derive(Parser)]
#[command(
    name = "spec",
    about = "Write the schemas and the declarations the bindings publish"
)]
struct Cli {
    #[command(subcommand)]
    command: Command,
}

#[derive(Subcommand)]
enum Command {
    /// JSON Schemas of the AST wire format, of plain data and of what the bindings hand out
    /// (`ast.schema.json`, `plain.schema.json`, `binding.schema.json`), derived from the Rust types.
    Schema {
        /// The directory to write them to.
        #[arg(long)]
        out: PathBuf,
        /// Fail if a file is missing or out of date, without writing.
        #[arg(long)]
        check: bool,
    },
    /// TypeScript declarations of the AST wire format and of plain data (`ast.d.ts`) and of what the
    /// bindings hand out (`binding.d.ts`), generated from the JSON Schemas.
    Typescript {
        /// The directory to write them to.
        #[arg(long)]
        out: PathBuf,
        /// Fail if a file is missing or out of date, without writing.
        #[arg(long)]
        check: bool,
    },
}

fn main() -> anyhow::Result<()> {
    match Cli::parse().command {
        Command::Schema { out, check } => {
            for (file, content) in schema::render() {
                write_or_check(&out.join(file), &content, check)?;
            }
        }
        Command::Typescript { out, check } => {
            for (file, rendered) in [
                (typescript::FILE, typescript::render()),
                (typescript::BINDING_FILE, typescript::render_binding()),
            ] {
                let text = rendered.map_err(|e| anyhow::anyhow!("cannot generate {file}: {e}"))?;
                write_or_check(&out.join(file), &text, check)?;
            }
        }
    }
    Ok(())
}

/// Writes `content` to `path`, or, with `check`, fails if `path` does not already hold it.
fn write_or_check(path: &Path, content: &str, check: bool) -> anyhow::Result<()> {
    if check {
        return match fs::read_to_string(path) {
            Ok(current) if current == content => Ok(()),
            Ok(_) => Err(anyhow::anyhow!(
                "{} is out of date; regenerate it with `just docs`",
                path.display()
            )),
            Err(e) => Err(anyhow::anyhow!(
                "cannot read {}: {e}; generate it with `just docs`",
                path.display()
            )),
        };
    }

    if let Some(parent) = path.parent().filter(|p| !p.as_os_str().is_empty()) {
        fs::create_dir_all(parent)?;
    }
    fs::write(path, content)?;
    println!("Wrote {}", path.display());
    Ok(())
}
