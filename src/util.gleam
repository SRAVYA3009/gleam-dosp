import gleam/int
import gleam/float

pub fn is_perfect_square(n: Int) -> Bool {
  case n < 0 {
    True -> False
    False ->{
      let r = float.sqrt(int.to_float(n)) |> float.floor |> int.truncate
      r * r == n || {r + 1} * {r + 1} == n || {r - 1} * {r - 1} == n
    }
  }
}

// Sum of k consecutive squares starting at s
pub fn sum_consecutive_squares(s: Int, k: Int) -> Int {
  let c = k * {k - 1} * {2 * k - 1} / 6
  k * s * s + k * {k - 1} * s + c
}
