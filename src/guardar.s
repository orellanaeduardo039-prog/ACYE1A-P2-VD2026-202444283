.text
.global guardar_bmp

// x0 = ruta del archivo nuevo
// x1 = dirección del BMP completo en memoria
// x2 = cantidad de bytes que hay que guardar
// Devuelve 0 si tuvo éxito o un número negativo si falló.
guardar_bmp:
    stp x19, x20, [sp, #-16]!
    stp x21, x22, [sp, #-16]!

    mov x19, x0             // Conserva la ruta de salida
    mov x20, x1             // Dirección del siguiente byte por escribir
    mov x21, x2             // Cantidad pendiente

    mov x0, #-100           // AT_FDCWD
    mov x1, x19             // Ruta
    mov x2, #193            // O_WRONLY (1) + O_CREAT (64) + O_EXCL (128)
    mov x3, #420            // Permisos 0644, expresados en decimal
    mov x8, #56             // openat
    svc #0
    cmp x0, #0
    b.lt guardar_fin        // Si ya existe, devuelve el error de Linux
    mov x22, x0             // Descriptor del archivo nuevo

guardar_escribir:
    cbz x21, guardar_cerrar
    mov x0, x22
    mov x1, x20
    mov x2, x21
    mov x8, #64             // write
    svc #0
    cmp x0, #0
    b.le guardar_error
    add x20, x20, x0        // Avanza lo que Linux realmente escribió
    sub x21, x21, x0
    b guardar_escribir

guardar_cerrar:
    mov x0, x22
    mov x8, #57             // close
    svc #0
    cbz x0, guardar_fin     // Si close devolvió 0, terminamos bien
    b guardar_borrar

guardar_error:
    mov x0, x22
    mov x8, #57             // Cierra antes de retirar la salida incompleta
    svc #0

guardar_borrar:
    mov x0, #-100
    mov x1, x19
    mov x2, #0
    mov x8, #35             // unlinkat: elimina la salida incompleta
    svc #0
    mov x0, #-1

guardar_fin:
    ldp x21, x22, [sp], #16
    ldp x19, x20, [sp], #16
    ret

