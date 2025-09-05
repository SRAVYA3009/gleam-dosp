import gleam/erlang
import gleam/list
import gleam/io
import gleam/int
import worker

pub fn boss_start(n: Int, k: Int, workers_count: Int) {
  let parent = erlang.self()

  // spawn workers
  let worker_pids =
    list.range(0, workers_count - 1)
    |> list.map(fn(_) { erlang.spawn(fn() { worker.worker_main() }) })

  // divide the range 1..n among workers
  let ranges = split_range(1, n, workers_count)

  // assign jobs
  list.zip(worker_pids, ranges)
  |> list.each(fn(pair) {
    case pair {
      #(pid, #(a, b)) ->
        erlang.send(pid, #("assign", a, b, k, parent))
    }
  })

  // wait for results
  collect_results(list.length(ranges), [])
}

fn split_range(a: Int, b: Int, parts: Int) -> List(#(Int, Int)) {
  let total = b - a + 1
  let base = total / parts
  let rem = total % parts
  split_range_go(a, base, rem, parts, 0, [])
}

fn split_range_go(
  start: Int,
  base: Int,
  rem: Int,
  parts: Int,
  i: Int,
  acc: List(#(Int, Int)),
) -> List(#(Int, Int)) {
  case i == parts {
    True -> list.reverse(acc)

    False -> {
    let extra =
  case i < rem {
    True -> 1
    False -> 0
  }

      let len = base + extra
      let ending = start + len - 1
      split_range_go(
        ending + 1,
        base,
        rem,
        parts,
        i + 1,
        list.cons(#(start, ending), acc),
      )}
  }
}

fn collect_results(remaining: Int, acc: List(List(Int))) {
  case remaining {
    0 -> show_results(acc)

    _ ->
      erlang.receive(fn(msg) {
        case msg {
          #("results", _pid, results) ->
            collect_results(remaining - 1, list.cons(results, acc))

          _ ->
            collect_results(remaining, acc)
        }
      })
  }
}

fn show_results(acc: List(List(Int))) {
  let all = list.flatten(acc)
  let sorted = list.sort(all, fn(a, b) { a < b })
  list.each(sorted, fn(s) { io.println(int.to_string(s)) })
}

