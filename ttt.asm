
dosseg
.model small
.stack 0100h

.data
    new_line db 13, 10, "$"

    game_draw db "_|_|_", 13, 10
              db "_|_|_", 13, 10
              db "_|_|_", 13, 10, "$"

    game_pointer dw 9 DUP(?)

    win_flag db 0
    player db "0$"

    game_over_message db "Game Over", 13, 10, "$"
    game_start_message db "Welcome to TIC TAC TOE!", 13, 10, "$"
    player_message db "PLAYER $"
    win_message db " WIN!$"
    type_message db "TYPE A POSITION (1-9): $"

.code

main proc

    mov ax, @data
    mov ds, ax

    call set_game_pointer

main_loop:

    call clear_screen

    lea dx, game_start_message
    call print

    lea dx, new_line
    call print

    lea dx, player_message
    call print

    lea dx, player
    call print

    lea dx, new_line
    call print

    lea dx, game_draw
    call print

    lea dx, new_line
    call print

    lea dx, type_message
    call print

    ; Read draw position
    call read_keyboard

    ; Calculate draw position
    sub al, 49
    mov ah, 0
    mov bx, ax
    shl bx, 1

    call update_draw
    
    cmp al, 0
    je main_loop

    call check

    ; Check if game ends
    cmp win_flag, 1
    
    jne continue_game
    jmp game_over
    
    call change_player
continue_game:

    call change_player

    jmp main_loop


change_player:

    lea si, player
    xor byte ptr [si], 1

    ret


update_draw:

    mov bx, game_pointer[bx]
    
    cmp byte ptr [bx], "_"
    jne invalid_move

    lea si, player

    cmp byte ptr [si], "0"
    je draw_x

    cmp byte ptr [si], "1"
    je draw_o
    
    mov al, 1
    ret
    
invalid_move:
    mov al, 0
    ret

draw_x:

    mov cl, "x"
    jmp update

draw_o:

    mov cl, "o"
    jmp update

update:

    mov byte ptr [bx], cl
    
    mov al, 1
    ret

    +
check:

    call check_line
    ret


check_line:

    mov cx, 0

check_line_loop:

    cmp cx, 0
    je first_line

    cmp cx, 1
    je second_line

    cmp cx, 2
    je third_line

    call check_column
    ret


first_line:

    mov si, 0
    jmp do_check_line

second_line:

    mov si, 6
    jmp do_check_line

third_line:

    mov si, 12
    jmp do_check_line


do_check_line:

    inc cx

    mov bx, game_pointer[si]
    mov al, [bx]

    cmp al, "_"
    je check_line_loop

    add si, 2
    mov bx, game_pointer[si]

    cmp al, [bx]
    jne check_line_loop

    add si, 2
    mov bx, game_pointer[si]

    cmp al, [bx]
    jne check_line_loop

    mov win_flag, 1
    ret


check_column:

    mov cx, 0

check_column_loop:

    cmp cx, 0
    je first_column

    cmp cx, 1
    je second_column

    cmp cx, 2
    je third_column

    call check_diagonal
    ret


first_column:

    mov si, 0
    jmp do_check_column

second_column:

    mov si, 2
    jmp do_check_column

third_column:

    mov si, 4
    jmp do_check_column


do_check_column:

    inc cx

    mov bx, game_pointer[si]
    mov al, [bx]

    cmp al, "_"
    je check_column_loop

    add si, 6
    mov bx, game_pointer[si]

    cmp al, [bx]
    jne check_column_loop

    add si, 6
    mov bx, game_pointer[si]

    cmp al, [bx]
    jne check_column_loop

    mov win_flag, 1
    ret


check_diagonal:

    mov cx, 0

check_diagonal_loop:

    cmp cx, 0
    je first_diagonal

    cmp cx, 1
    je second_diagonal

    ret


first_diagonal:

    mov si, 0
    mov dx, 8
    jmp do_check_diagonal

second_diagonal:

    mov si, 4
    mov dx, 4
    jmp do_check_diagonal


do_check_diagonal:

    inc cx

    mov bx, game_pointer[si]
    mov al, [bx]

    cmp al, "_"
    je check_diagonal_loop

    add si, dx
    mov bx, game_pointer[si]

    cmp al, [bx]
    jne check_diagonal_loop

    add si, dx
    mov bx, game_pointer[si]

    cmp al, [bx]
    jne check_diagonal_loop

    mov win_flag, 1
    ret


game_over:

    call clear_screen

    lea dx, game_start_message
    call print

    lea dx, new_line
    call print

    lea dx, game_draw
    call print

    lea dx, new_line
    call print

    lea dx, game_over_message
    call print

    lea dx, player_message
    call print

    lea dx, player
    call print

    lea dx, win_message
    call print

    jmp fim


set_game_pointer:

    lea si, game_draw
    lea bx, game_pointer

    mov cx, 9

loop_1:

    cmp cx, 6
    je add_1

    cmp cx, 3
    je add_1

    jmp add_2

add_1:

    add si, 1
    jmp add_2

add_2:

    mov word ptr [bx], si
    add si, 2

    add bx, 2

    loop loop_1

    ret


print:

    mov ah, 9
    int 21h

    ret


clear_screen:

    mov ah, 0Fh
    int 10h

    mov ah, 0
    int 10h

    ret


read_keyboard:

    mov ah, 01h
    int 21h

    ret


fim:

    mov ax, 4C00h
    int 21h

main endp

end main
