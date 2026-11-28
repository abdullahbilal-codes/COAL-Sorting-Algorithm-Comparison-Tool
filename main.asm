INCLUDE Irvine32.inc

ARRAY_SIZE EQU 12

.data
    ; text prompts
    msgTitle        BYTE "==============================================", 0dh, 0ah
                    BYTE "   SORTING ALGORITHM COMPARISON TOOL", 0dh, 0ah
                    BYTE "==============================================", 0dh, 0ah, 0
    msgEnterNum     BYTE "Enter number ", 0
    msgColon        BYTE ": ", 0
    msgOrderPrompt  BYTE 0dh, 0ah, "Choose order: [1] Ascending  [2] Descending: ", 0
    msgBadOrder     BYTE "Invalid choice. Please enter 1 or 2.", 0dh, 0ah, 0
    msgOrig         BYTE 0dh, 0ah, "Original array: ", 0
    msgBubble       BYTE 0dh, 0ah, 0dh, 0ah, "--- Bubble Sort Result ---", 0dh, 0ah, 0
    msgSelection    BYTE 0dh, 0ah, "--- Selection Sort Result ---", 0dh, 0ah, 0
    msgInsertion    BYTE 0dh, 0ah, "--- Insertion Sort Result ---", 0dh, 0ah, 0
    msgCmpLabel     BYTE "   Comparisons: ", 0
    msgSwpLabel     BYTE "   Swaps: ", 0

    ; table formatting
    msgTableHdr     BYTE 0dh, 0ah, "=========== COMPARISON TABLE ===========", 0dh, 0ah
                    BYTE "Algorithm      Comparisons   Swaps", 0dh, 0ah, 0
    msgRowBubble    BYTE "Bubble Sort    ", 0
    msgRowSelection BYTE "Selection Sort ", 0
    msgRowInsertion BYTE "Insertion Sort ", 0

    msgMostEff      BYTE 0dh, 0ah, "Most efficient algorithm: ", 0
    msgNameBubble   BYTE "Bubble Sort", 0dh, 0ah, 0
    msgNameSelect   BYTE "Selection Sort", 0dh, 0ah, 0
    msgNameInsert   BYTE "Insertion Sort", 0dh, 0ah, 0
    msgSpaces       BYTE "           ", 0

    ; arrays
    origArray       DWORD ARRAY_SIZE DUP(0)
    workArray       DWORD ARRAY_SIZE DUP(0)
    sortOrder       DWORD 1

    ; counters for each sort
    bubbleCmp       DWORD 0
    bubbleSwp       DWORD 0
    selectCmp       DWORD 0
    selectSwp       DWORD 0
    insertCmp       DWORD 0
    insertSwp       DWORD 0

.code
main PROC
    mov edx, OFFSET msgTitle
    call WriteString

    ; read user input
    call ReadArray

    mov edx, OFFSET msgOrig
    call WriteString
    call PrintOrig

    ; get order (asks again until the user enters 1 or 2)
getOrder:
    mov edx, OFFSET msgOrderPrompt
    call WriteString
    call ReadInt
    cmp eax, 1
    je orderOk
    cmp eax, 2
    je orderOk
    mov edx, OFFSET msgBadOrder
    call WriteString
    jmp getOrder
orderOk:
    mov sortOrder, eax
    call Crlf

    ; run bubble sort
    call CopyArray
    mov bubbleCmp, 0
    mov bubbleSwp, 0
    call BubbleSort

    mov edx, OFFSET msgBubble
    call WriteString
    call PrintArray
    call PrintCountersBubble

    ; run selection sort
    call CopyArray
    mov selectCmp, 0
    mov selectSwp, 0
    call SelectionSort

    mov edx, OFFSET msgSelection
    call WriteString
    call PrintArray
    call PrintCountersSelection

    ; run insertion sort
    call CopyArray
    mov insertCmp, 0
    mov insertSwp, 0
    call InsertionSort

    mov edx, OFFSET msgInsertion
    call WriteString
    call PrintArray
    call PrintCountersInsertion

    ; show results
    call PrintTable
    call FindMostEfficient

    call Crlf
    call WaitMsg
    exit
main ENDP

ReadArray PROC
    mov ecx, ARRAY_SIZE
    mov esi, 0
loop1:
    mov edx, OFFSET msgEnterNum
    call WriteString
    mov eax, esi
    inc eax
    call WriteDec
    mov edx, OFFSET msgColon
    call WriteString

    call ReadInt
    mov origArray[esi*4], eax

    inc esi
    loop loop1
    ret
ReadArray ENDP

CopyArray PROC
    mov ecx, ARRAY_SIZE
    mov esi, 0
loop2:
    mov eax, origArray[esi*4]
    mov workArray[esi*4], eax
    inc esi
    loop loop2
    ret
CopyArray ENDP

BubbleSort PROC
    mov ecx, ARRAY_SIZE
    dec ecx                ; number of passes = n-1
outer1:
    push ecx               ; save outer loop counter on stack
    mov esi, 0             ; reset inner index
inner1:
    mov eax, workArray[esi*4]
    mov ebx, workArray[esi*4 + 4]
    inc bubbleCmp

    ; check ascending or descending
    cmp sortOrder, 1
    jne desc1

    cmp eax, ebx
    jle skip1
    jmp doSwap1
desc1:
    cmp eax, ebx
    jge skip1
doSwap1:
    mov workArray[esi*4], ebx
    mov workArray[esi*4 + 4], eax
    inc bubbleSwp
skip1:
    inc esi
    cmp esi, ecx           ; FIXED: inner loop runs ecx times (shrinks each pass)
    jl inner1
    pop ecx                ; restore outer counter
    loop outer1            ; repeat outer loop
    ret
BubbleSort ENDP

SelectionSort PROC
    mov ecx, 0
outer2:
    mov edx, ecx           ; assume current position holds the minimum
    mov esi, ecx
    inc esi
inner2:
    cmp esi, ARRAY_SIZE
    jge after2

    mov eax, workArray[esi*4]  ; current element
    mov ebx, workArray[edx*4]  ; assumed minimum
    inc selectCmp

    cmp sortOrder, 1
    jne desc2

    cmp eax, ebx
    jge noMin                  ; if current >= min, keep old
    mov edx, esi               ; update new minimum index
    jmp noMin
desc2:
    cmp eax, ebx
    jle noMin
    mov edx, esi
noMin:
    inc esi
    jmp inner2

after2:
    cmp ecx, edx
    je skip2
    mov eax, workArray[ecx*4]
    mov ebx, workArray[edx*4]
    mov workArray[ecx*4], ebx
    mov workArray[edx*4], eax
    inc selectSwp
skip2:
    inc ecx
    cmp ecx, ARRAY_SIZE
    jl outer2
    ret
SelectionSort ENDP

InsertionSort PROC
    mov ecx, 1
outer3:
    cmp ecx, ARRAY_SIZE
    jge done3
    mov eax, workArray[ecx*4]  ; key
    mov ebx, ecx
    dec ebx

inner3:
    cmp ebx, 0
    jl place3

    mov edx, workArray[ebx*4]
    inc insertCmp

    cmp sortOrder, 1
    jne desc3

    cmp edx, eax
    jle place3
    jmp shift3
desc3:
    cmp edx, eax
    jge place3
shift3:
    mov workArray[ebx*4 + 4], edx  ; shift element to right
    inc insertSwp                  ; count the swap
    dec ebx                        ; move to previous element
    jmp inner3                     ; repeat loop

place3:
    mov workArray[ebx*4 + 4], eax
    inc ecx
    jmp outer3
done3:
    ret
InsertionSort ENDP

; prints workArray (signed values, so negatives show correctly)
PrintArray PROC
    mov ecx, ARRAY_SIZE
    mov esi, 0
printLoop:
    mov eax, workArray[esi*4]
    call WriteInt
    mov al, ' '
    call WriteChar
    inc esi
    loop printLoop
    call Crlf
    ret
PrintArray ENDP

; prints origArray (used for the "Original array" line)
PrintOrig PROC
    mov ecx, ARRAY_SIZE
    mov esi, 0
origLoop:
    mov eax, origArray[esi*4]
    call WriteInt
    mov al, ' '
    call WriteChar
    inc esi
    loop origLoop
    call Crlf
    ret
PrintOrig ENDP

PrintCountersBubble PROC
    mov edx, OFFSET msgCmpLabel
    call WriteString
    mov eax, bubbleCmp
    call WriteDec
    mov edx, OFFSET msgSwpLabel
    call WriteString
    mov eax, bubbleSwp
    call WriteDec
    call Crlf
    ret
PrintCountersBubble ENDP

PrintCountersSelection PROC
    mov edx, OFFSET msgCmpLabel
    call WriteString
    mov eax, selectCmp
    call WriteDec
    mov edx, OFFSET msgSwpLabel
    call WriteString
    mov eax, selectSwp
    call WriteDec
    call Crlf
    ret
PrintCountersSelection ENDP

PrintCountersInsertion PROC
    mov edx, OFFSET msgCmpLabel
    call WriteString
    mov eax, insertCmp
    call WriteDec
    mov edx, OFFSET msgSwpLabel
    call WriteString
    mov eax, insertSwp
    call WriteDec
    call Crlf
    ret
PrintCountersInsertion ENDP

PrintTable PROC
    mov edx, OFFSET msgTableHdr
    call WriteString

    ; print bubble row
    mov edx, OFFSET msgRowBubble
    call WriteString
    mov eax, bubbleCmp
    call PrintPadded
    mov eax, bubbleSwp
    call WriteDec
    call Crlf

    ; print selection row
    mov edx, OFFSET msgRowSelection
    call WriteString
    mov eax, selectCmp
    call PrintPadded
    mov eax, selectSwp
    call WriteDec
    call Crlf

    ; print insertion row
    mov edx, OFFSET msgRowInsertion
    call WriteString
    mov eax, insertCmp
    call PrintPadded
    mov eax, insertSwp
    call WriteDec
    call Crlf
    ret
PrintTable ENDP

PrintPadded PROC
    call WriteDec
    mov edx, OFFSET msgSpaces
    call WriteString
    ret
PrintPadded ENDP

FindMostEfficient PROC
    mov edx, OFFSET msgMostEff
    call WriteString

    ; check totals
    mov eax, bubbleCmp     ; load comparisons
    add eax, bubbleSwp     ; add swaps to get total
    mov ebx, eax           ; store best total
    mov ecx, 1             ; set winner flag

    mov eax, selectCmp
    add eax, selectSwp
    cmp eax, ebx
    jge checkIns
    mov ebx, eax
    mov ecx, 2

checkIns:
    mov eax, insertCmp
    add eax, insertSwp
    cmp eax, ebx
    jge printWin
    mov ebx, eax
    mov ecx, 3

printWin:
    cmp ecx, 1
    jne try2
    mov edx, OFFSET msgNameBubble
    jmp show
try2:
    cmp ecx, 2
    jne try3
    mov edx, OFFSET msgNameSelect
    jmp show
try3:
    mov edx, OFFSET msgNameInsert
show:
    call WriteString
    ret
FindMostEfficient ENDP

END main