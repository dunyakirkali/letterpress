package main

import (
	"fmt"
	"log"
	"os"
)

func triangle(x, y, size, depth int) string {
	if depth == 0 {
		return fmt.Sprintf("<polygon points=\"%d,%d %d,%d %d,%d\"/>\n",
			x+size/2, y, x, y+size, x+size, y+size)
	}
	half := size / 2
	return triangle(x+half/2, y, half, depth-1) +
		triangle(x, y+half, half, depth-1) +
		triangle(x+half, y+half, half, depth-1)
}

func main() {
	const header = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"
     width="800" height="693" preserveAspectRatio="none">
`
	svg := header + triangle(0, 0, 64, 5) + "</svg>\n"
	if err := os.WriteFile("sierpinski.svg", []byte(svg), 0644); err != nil {
		log.Fatal(err)
	}
}
