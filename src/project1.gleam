import gleam/io
import gleam/string
import gleam/int
import boss

pub fn main() {
  let line = io.read_line()
  case line {
    Ok(l) ->
      handle_line(l)

    Error(_) ->
      io.println("No input provided")
  }
}

fn handle_line(l: String) {
  let parts = string.split(l, " ")
  case parts {
    [n_str, k_str] ->
      case #(int.parse(n_str), int.parse(k_str)) {
        #(Ok(n), Ok(k)) -> boss.boss_start(n, k, 4) // using 4 workers
        _ -> io.println("Please enter two integers")
      }

    _ ->
      io.println("Please enter two integers")
  }
}
