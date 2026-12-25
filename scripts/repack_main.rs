use optivorbis::{OggToOgg, Remuxer};
use std::{env, fs::File, io::BufReader};
fn main() {
    let a: Vec<String> = env::args().collect();
    let mut i = BufReader::new(File::open(&a[1]).unwrap());
    let mut o = File::create(&a[2]).unwrap();
    match OggToOgg::new_with_defaults().remux(&mut i, &mut o) { Ok(_) => (), Err(e) => { eprintln!("{:?}", e); std::process::exit(1) } }
}
