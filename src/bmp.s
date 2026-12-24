.text
.global abrir_bmp

// Entrada: x0 = dirección de una ruta terminada en cero.
// Salida:  x0 = descriptor del archivo abierto, o un número negativo.
abrir_bmp:
    ldrb w1, [x0]          // Primer carácter de la ruta
    cmp  w1, #'/'          // Una ruta absoluta en Linux empieza con /
    b.ne ruta_invalida

    mov x1, x0             // openat recibe la ruta en x1
    mov x0, #-100          // AT_FDCWD: referencia al directorio actual
    mov x2, #0             // Abrir para lectura
    mov x3, #0
    mov x8, #56            // Linux ARM64: openat
    svc #0
    ret


.global validar_cabecera

// x0 = dirección de los 54 bytes de cabecera ya leídos
// x1 = tamaño real del archivo en bytes
// Devuelve w0 = 0 si es válido, o w0 = 103 si es inválido.
validar_cabecera:
    ldrb w2, [x0]
    cmp  w2, #'B'
    b.ne bmp_invalido
    ldrb w2, [x0, #1]
    cmp  w2, #'M'
    b.ne bmp_invalido

    ldur w2, [x0, #14]     // Tamaño de la cabecera de información
    cmp  w2, #40
    b.lo bmp_invalido

    ldrh w3, [x0, #26]     // Planos: debe haber uno
    cmp  w3, #1
    b.ne bmp_invalido
    ldrh w3, [x0, #28]     // Bits por píxel
    cmp  w3, #24
    b.ne bmp_invalido
    ldur w3, [x0, #30]     // Compresión: 0 significa sin compresión
    cbnz w3, bmp_invalido

    ldur w4, [x0, #10]     // Posición donde empiezan los píxeles
    add  x2, x2, #14       // Fin de ambas cabeceras
    cmp  x4, x2
    b.lo bmp_invalido      // Los píxeles no pueden empezar dentro de la cabecera

    ldur w5, [x0, #18]     // Ancho
    cmp  w5, #0
    b.le bmp_invalido
    ldursw x6, [x0, #22]   // Alto con signo, extendido a 64 bits
    cmp  x6, #0
    b.eq bmp_invalido
    cneg x6, x6, lt        // Cantidad de filas = valor absoluto del alto

    add  x5, x5, x5, lsl #1   // Ancho × 3 bytes de color
    add  x5, x5, #3
    and  x5, x5, #-4          // Bytes por fila, incluyendo relleno

    cmp  x4, x1
    b.hi bmp_invalido
    sub  x7, x1, x4        // Bytes disponibles desde el primer píxel
    udiv x7, x7, x5        // Filas completas que caben en esos bytes
    cmp  x6, x7
    b.hi bmp_invalido

    mov w0, #0
    ret

bmp_invalido:
    mov w0, #103
    ret

ruta_invalida:
    mov x0, #-22           // Argumento inválido
    ret

