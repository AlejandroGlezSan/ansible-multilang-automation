package main

import "fmt"

func main() {
    fmt.Println("¡Hola desde Go!")

    // Ejemplo de función
    suma := sum(5, 3)
    fmt.Printf("5 + 3 = %d\n", suma)

    // Ejemplo de slice y range
    numeros := []int{2, 4, 6, 8}
    for i, v := range numeros {
        fmt.Printf("Índice %d: %d\n", i, v)
    }
}

func sum(a, b int) int {
    return a + b
}