defmodule Sierpinski do
  def triangle(x, y, size, 0) do
    top = "#{x + div(size, 2)},#{y}"
    left = "#{x},#{y + size}"
    right = "#{x + size},#{y + size}"
    ~s(<polygon points="#{top} #{left} #{right}"/>\n)
  end

  def triangle(x, y, size, depth) do
    half = div(size, 2)

    [
      triangle(x + div(half, 2), y, half, depth - 1),
      triangle(x, y + half, half, depth - 1),
      triangle(x + half, y + half, half, depth - 1)
    ]
  end
end

header = """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"
     width="800" height="693" preserveAspectRatio="none">
"""

triangles = Sierpinski.triangle(0, 0, 64, 5)
File.write!("sierpinski.svg", [header, triangles, "</svg>\n"])
