#!/usr/bin/env ruby

puts "¡Hola desde Ruby!"

# Ejemplo de clase
class Saludador
  def initialize(nombre)
    @nombre = nombre
  end

  def saludar
    puts "Hola, #{@nombre}!"
  end
end

Saludador.new("Mundo").saludar

# Ejemplo de array y each
[1, 2, 3, 4].each do |num|
  puts "Número: #{num}"
end