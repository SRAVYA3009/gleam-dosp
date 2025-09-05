import gleam/erlang
import util
import gleam/list

pub fn worker_main() {
  loop()
}

fn loop() {
  erlang.receive(fn(message) {
    // Outer case binds message to a single variable
    case message {
      msg ->case msg {
          #("assign", start_i, end_i, k, boss_pid) ->
            let results = find_valid_starts(start_i, end_i, k)
            let _ = erlang.send(boss_pid, #("results", erlang.self(), results))
            loop() // final expression

          #("stop") ->
            True

          _ ->
            loop()
        }
    }
  })
}

fn find_valid_starts(a: Int, b: Int, k: Int) -> List(Int) {
  list.range(a, b)
  |> list.filter(fn(s) {
    util.sum_consecutive_squares(s, k)
    |> util.is_perfect_square
  })
}
