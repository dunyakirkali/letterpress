package main

import (
	"fmt"
	"log"
	"math/cmplx"
	"os"
)

func shade(c complex128) byte {
	var z complex128
	for left := 255; left > 0; left-- {
		if cmplx.Abs(z) > 2 {
			return byte(left)
		}
		z = z*z + c
	}
	return 0
}

func main() {
	const size = 512
	header := fmt.Sprintf("P5\n%d %d\n255\n", size, size)
	image := []byte(header)
	for row := 0; row < size; row++ {
		for col := 0; col < size; col++ {
			a := 3*float64(col)/size - 2
			b := 1.5 - 3*float64(row)/size
			image = append(image, shade(complex(a, b)))
		}
	}
	if err := os.WriteFile("mandelbrot.pgm", image, 0644); err != nil {
		log.Fatal(err)
	}
}
