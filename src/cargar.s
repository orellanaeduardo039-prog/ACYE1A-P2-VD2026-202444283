.text
.global cargar_bmp

// x0 = ruta absoluta
// x1 = dirección del espacio donde guardar el archivo
// x2 = capacidad de ese espacio, en bytes
// Devuelve en x0 el tamaño cargado, o un valor negativo si falla.
cargar_bmp:
    stp x19, x20, [sp, #-16]!
    stp x21, x22, [sp, #-16]!
    stp x23, x30, [sp, #-16]!

    mov x19, x1             // Inicio del búfer
    mov x20, x2             // Capacidad del búfer
    bl abrir_bmp            // Reutiliza tu rutina de src/bmp.s
    cmp x0, #0
    b.lt cargar_fin
    mov x21, x0             // Descriptor abierto

    mov x1, #0
    mov x2, #2              // SEEK_END
    mov x8, #62             // lseek: averigua el tamaño real
    svc #0
    cmp x0, #54
    b.lt cargar_error
    cmp x0, x20
    b.hi cargar_error
    mov x22, x0             // Tamaño del archivo

    mov x0, x21
    mov x1, #0
    mov x2, #0              // SEEK_SET
    mov x8, #62
    svc #0                  // Regresa al inicio para poder leer
    cmp x0, #0
    b.lt cargar_error

    mov x23, #0             // Bytes cargados hasta ahora

cargar_leer:
    mov x0, x21
    add x1, x19, x23        // Escribe después de los bytes ya recibidos
    sub x2, x22, x23        // Pide solo los bytes pendientes
    mov x8, #63             // read
    svc #0
    cmp x0, #0
    b.le cargar_error
    add x23, x23, x0
    cmp x23, x22
    b.lo cargar_leer

    mov x0, x19
    mov x1, x22
    bl validar_cabecera     // Reutiliza la validación que acabás de probar
    cbnz w0, cargar_error
    b cargar_cerrar

cargar_error:
    mov x22, #-1

cargar_cerrar:
    mov x0, x21
    mov x8, #57             // close
    svc #0
    mov x0, x22             // Tamaño cargado o -1

cargar_fin:
    ldp x23, x30, [sp], #16
    ldp x21, x22, [sp], #16
    ldp x19, x20, [sp], #16
    ret
