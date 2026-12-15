defmodule Mandelbrot do
  def shade(a, b), do: iterate(a, b, 0.0, 0.0, 255)

  defp iterate(a, b, x, y, left) do
    if x * x + y * y > 4 or left == 0 do
      left
    else
      iterate(a, b, x * x - y * y + a, 2 * x * y + b, left - 1)
    end
  end
end

size = 512

pixels =
  for row <- 0..(size - 1), col <- 0..(size - 1), into: <<>> do
    a = 3 * col / size - 2
    b = 1.5 - 3 * row / size
    <<Mandelbrot.shade(a, b)>>
  end

header = "P5\n#{size} #{size}\n255\n"
File.write!("mandelbrot.pgm", [header, pixels])
