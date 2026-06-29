.MODEL SMALL
.STACK 100H

.DATA

MAX_ENTRIES EQU 20
NAME_LEN EQU 30
SPEC_LEN EQU 20
DISEASE_LEN EQU 20
TIME_LEN EQU 12

doctorCount DW 0
patientCount DW 0
appointmentCount DW 0
billCount DW 0

doctorsNames DB MAX_ENTRIES*NAME_LEN DUP(0)
doctorsSpec DB MAX_ENTRIES*SPEC_LEN DUP(0)

patientsNames DB MAX_ENTRIES*NAME_LEN DUP(0)
patientsAge DB MAX_ENTRIES DUP(0)
patientsDisease DB MAX_ENTRIES*DISEASE_LEN DUP(0)

appointmentsDocId DB MAX_ENTRIES DUP(0)
appointmentsPatId DB MAX_ENTRIES DUP(0)
appointmentsTime DB MAX_ENTRIES*TIME_LEN DUP(0)

billsPatId DB MAX_ENTRIES DUP(0)
billsAmount DW MAX_ENTRIES DUP(0)

; Correct DOS input buffer
inputBuf DB 64
         DB ?
         DB 64 DUP(0)

crlf DB 0Dh,0Ah,'$'

menuText DB 13,10,'--- HOSPITAL MANAGEMENT SYSTEM ---',13,10
DB '1. Add Doctor',13,10
DB '2. Display Doctors',13,10
DB '3. Add Patient',13,10
DB '4. Display Patients',13,10
DB '5. Schedule Appointment',13,10
DB '6. Display Appointments',13,10
DB '7. Generate Bill',13,10
DB '8. Display Bills',13,10
DB '0. Exit',13,10,'$'

promptChoice DB 'Enter your choice: $'
promptName DB 'Enter Name: $'
promptSpec DB 'Enter Specialization: $'
promptAge DB 'Enter Age: $'
promptDisease DB 'Enter Disease: $'
promptDocId DB 'Enter Doctor ID: $'
promptPatId DB 'Enter Patient ID: $'
promptTime DB 'Enter Appointment Time: $'
promptAmount DB 'Enter Bill Amount: $'

msgOK DB 13,10,'Operation successful.',13,10,'$'
msgInvalid DB 13,10,'Invalid input or no data.',13,10,'$'

.CODE

; ===============================
; PRINT STRING
; ===============================
PrintString PROC
    MOV AH,09H
    INT 21H
    RET
PrintString ENDP

; ===============================
; READ STRING
; ===============================
ReadLine PROC
    MOV AH,0AH
    MOV DX,OFFSET inputBuf
    INT 21H
    RET
ReadLine ENDP

; ===============================
; READ SINGLE DIGIT NUMBER
; ===============================
ReadNumber PROC
    MOV AH,01H
    INT 21H
    SUB AL,'0'
    MOV AH,0
    RET
ReadNumber ENDP

; ===============================
; PRINT SINGLE DIGIT
; ===============================
PrintDigit PROC
    ADD AL,'0'
    MOV DL,AL
    MOV AH,02H
    INT 21H
    RET
PrintDigit ENDP

; ===============================
; PRINT FIXED LENGTH STRING
; ===============================
PrintFixedString PROC
    ; SI = string address
    ; CX = max length

NEXT_CHAR:
    MOV DL,[SI]

    CMP DL,0
    JE DONE_PRINT

    CMP DL,13
    JE DONE_PRINT

    MOV AH,02H
    INT 21H

    INC SI
    LOOP NEXT_CHAR

DONE_PRINT:
    RET
PrintFixedString ENDP

; ===============================
; MAIN PROGRAM
; ===============================
START:

    MOV AX,@DATA
    MOV DS,AX

MAIN_MENU:

    MOV DX,OFFSET menuText
    CALL PrintString

    MOV DX,OFFSET promptChoice
    CALL PrintString

    CALL ReadNumber
    MOV BL,AL

    CMP BL,0
    JE EXIT_PROGRAM

    CMP BL,1
    JE ADD_DOCTOR

    CMP BL,2
    JE SHOW_DOCTORS

    CMP BL,3
    JE ADD_PATIENT

    CMP BL,4
    JE SHOW_PATIENTS

    CMP BL,5
    JE ADD_APPOINTMENT

    CMP BL,6
    JE SHOW_APPOINTMENTS

    CMP BL,7
    JE ADD_BILL

    CMP BL,8
    JE SHOW_BILLS

    JMP MAIN_MENU

; ===============================
; ADD DOCTOR
; ===============================
ADD_DOCTOR:

    MOV AX,doctorCount
    CMP AX,MAX_ENTRIES
    JGE INVALID

    ; NAME
    MOV DX,OFFSET promptName
    CALL PrintString
    CALL ReadLine

    MOV BX,doctorCount
    MOV AX,BX
    MOV DX,NAME_LEN
    MUL DX

    MOV SI,OFFSET doctorsNames
    ADD SI,AX

    LEA DI,inputBuf+2
    MOV CX,NAME_LEN

COPY_DOC_NAME:
    MOV AL,[DI]
    MOV [SI],AL
    INC DI
    INC SI
    LOOP COPY_DOC_NAME

    ; SPECIALIZATION
    MOV DX,OFFSET promptSpec
    CALL PrintString
    CALL ReadLine

    MOV BX,doctorCount
    MOV AX,BX
    MOV DX,SPEC_LEN
    MUL DX

    MOV SI,OFFSET doctorsSpec
    ADD SI,AX

    LEA DI,inputBuf+2
    MOV CX,SPEC_LEN

COPY_DOC_SPEC:
    MOV AL,[DI]
    MOV [SI],AL
    INC DI
    INC SI
    LOOP COPY_DOC_SPEC

    INC doctorCount

    MOV DX,OFFSET msgOK
    CALL PrintString

    JMP MAIN_MENU

; ===============================
; DISPLAY DOCTORS
; ===============================
SHOW_DOCTORS:

    MOV AX,doctorCount
    CMP AX,0
    JE INVALID

    MOV CX,AX
    MOV BX,0

DOC_LOOP:

    ; PRINT ID
    MOV AL,BL
    INC AL
    CALL PrintDigit

    MOV DL,'.'
    MOV AH,02H
    INT 21H

    MOV DL,' '
    MOV AH,02H
    INT 21H

    ; CALCULATE NAME ADDRESS
    MOV AX,BX
    MOV DX,NAME_LEN
    MUL DX

    MOV SI,OFFSET doctorsNames
    ADD SI,AX

    MOV CX,NAME_LEN
    CALL PrintFixedString

    MOV DX,OFFSET crlf
    CALL PrintString

    INC BX
    LOOP DOC_LOOP

    JMP MAIN_MENU

; ===============================
; ADD PATIENT
; ===============================
ADD_PATIENT:

    MOV AX,patientCount
    CMP AX,MAX_ENTRIES
    JGE INVALID

    ; NAME
    MOV DX,OFFSET promptName
    CALL PrintString
    CALL ReadLine

    MOV BX,patientCount
    MOV AX,BX
    MOV DX,NAME_LEN
    MUL DX

    MOV SI,OFFSET patientsNames
    ADD SI,AX

    LEA DI,inputBuf+2
    MOV CX,NAME_LEN

COPY_PAT_NAME:
    MOV AL,[DI]
    MOV [SI],AL
    INC DI
    INC SI
    LOOP COPY_PAT_NAME

    ; AGE
    MOV DX,OFFSET promptAge
    CALL PrintString
    CALL ReadNumber

    MOV BX,patientCount
    MOV SI,OFFSET patientsAge
    ADD SI,BX
    MOV [SI],AL

    ; DISEASE
    MOV DX,OFFSET promptDisease
    CALL PrintString
    CALL ReadLine

    MOV BX,patientCount
    MOV AX,BX
    MOV DX,DISEASE_LEN
    MUL DX

    MOV SI,OFFSET patientsDisease
    ADD SI,AX

    LEA DI,inputBuf+2
    MOV CX,DISEASE_LEN

COPY_DISEASE:
    MOV AL,[DI]
    MOV [SI],AL
    INC DI
    INC SI
    LOOP COPY_DISEASE

    INC patientCount

    MOV DX,OFFSET msgOK
    CALL PrintString

    JMP MAIN_MENU

; ===============================
; DISPLAY PATIENTS
; ===============================
SHOW_PATIENTS:

    MOV AX,patientCount
    CMP AX,0
    JE INVALID

    MOV CX,AX
    MOV BX,0

PAT_LOOP:

    MOV AL,BL
    INC AL
    CALL PrintDigit

    MOV DL,'.'
    MOV AH,02H
    INT 21H

    MOV DL,' '
    MOV AH,02H
    INT 21H

    MOV AX,BX
    MOV DX,NAME_LEN
    MUL DX

    MOV SI,OFFSET patientsNames
    ADD SI,AX

    MOV CX,NAME_LEN
    CALL PrintFixedString

    MOV DX,OFFSET crlf
    CALL PrintString

    INC BX
    LOOP PAT_LOOP

    JMP MAIN_MENU

; ===============================
; ADD APPOINTMENT
; ===============================
ADD_APPOINTMENT:

    MOV AX,appointmentCount
    CMP AX,MAX_ENTRIES
    JGE INVALID

    MOV DX,OFFSET promptDocId
    CALL PrintString
    CALL ReadNumber
    MOV BL,AL

    MOV DX,OFFSET promptPatId
    CALL PrintString
    CALL ReadNumber
    MOV BH,AL

    MOV DX,OFFSET promptTime
    CALL PrintString
    CALL ReadLine

    MOV SI,appointmentCount

    MOV DI,OFFSET appointmentsDocId
    ADD DI,SI
    MOV [DI],BL

    MOV DI,OFFSET appointmentsPatId
    ADD DI,SI
    MOV [DI],BH

    MOV AX,SI
    MOV DX,TIME_LEN
    MUL DX

    MOV SI,OFFSET appointmentsTime
    ADD SI,AX

    LEA DI,inputBuf+2
    MOV CX,TIME_LEN

COPY_TIME:
    MOV AL,[DI]
    MOV [SI],AL
    INC DI
    INC SI
    LOOP COPY_TIME

    INC appointmentCount

    MOV DX,OFFSET msgOK
    CALL PrintString

    JMP MAIN_MENU

; ===============================
; DISPLAY APPOINTMENTS
; ===============================
SHOW_APPOINTMENTS:

    MOV AX,appointmentCount
    CMP AX,0
    JE INVALID

    MOV CX,AX
    MOV BX,0

APP_LOOP:

    MOV AL,BL
    INC AL
    CALL PrintDigit

    MOV DX,OFFSET crlf
    CALL PrintString

    INC BX
    LOOP APP_LOOP

    JMP MAIN_MENU

; ===============================
; ADD BILL
; ===============================
ADD_BILL:

    MOV AX,billCount
    CMP AX,MAX_ENTRIES
    JGE INVALID

    MOV DX,OFFSET promptPatId
    CALL PrintString
    CALL ReadNumber
    MOV BL,AL

    MOV DX,OFFSET promptAmount
    CALL PrintString
    CALL ReadNumber
    MOV BH,AL

    MOV SI,billCount

    MOV DI,OFFSET billsPatId
    ADD DI,SI
    MOV [DI],BL

    MOV AX,SI
    SHL AX,1

    MOV DI,OFFSET billsAmount
    ADD DI,AX

    MOV AL,BH
    CBW
    MOV [DI],AX

    INC billCount

    MOV DX,OFFSET msgOK
    CALL PrintString

    JMP MAIN_MENU

; ===============================
; DISPLAY BILLS
; ===============================
SHOW_BILLS:

    MOV AX,billCount
    CMP AX,0
    JE INVALID

    MOV CX,AX
    MOV BX,0

BILL_LOOP:

    MOV AL,BL
    INC AL
    CALL PrintDigit

    MOV DX,OFFSET crlf
    CALL PrintString

    INC BX
    LOOP BILL_LOOP

    JMP MAIN_MENU

; ===============================
; INVALID
; ===============================
INVALID:

    MOV DX,OFFSET msgInvalid
    CALL PrintString
    JMP MAIN_MENU

; ===============================
; EXIT
; ===============================
EXIT_PROGRAM:

    MOV AH,4CH
    INT 21H

END START