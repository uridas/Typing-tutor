.386
.model flat, stdcall
.stack 4096

ExitProcess PROTO,
dwExitCode:DWORD

INCLUDE Irvine32.inc

.data

ENDLINE EQU 30
DELAYMSECONDS EQU 100


sentenceIndex BYTE 0
newline BYTE 0Ah, 0h																	;Newline character
str1 BYTE "Welcome to typing tutor.", 0													;Sentences used for the menus
str2 BYTE "Option 1: Basic Typing Test", 0
str3 BYTE "Option 2: Typing Game", 0
str4 BYTE "Option 3: Show Statistics", 0
str5 BYTE "You died. Game over.", 0
str6 BYTE "Number of correct words typed: ", 0
str7 BYTE "Number of wrong words typed: ", 0
str8 BYTE "Number of characters typed in total: ", 0
str9 BYTE "Accuracy: ", 0


str10 BYTE "Because of the laboriousness of the translation process,", 0				;Sentences used for the basic typing test
str11 BYTE "since the 1940s efforts have been made, with varying", 0
str12 BYTE "degrees of success, to automate translation or to", 0
str13 BYTE "mechanically aid the human translator. More recently, the", 0
str14 BYTE "rise of the Internet has fostered a world-wide market for", 0
str15 BYTE "translation services and has facilitated 'language", 0
str16 BYTE "localization'. Ideally, the translator must know both", 0
str17 BYTE "languages, as well as the subject that is to be translated.", 0

nullChar BYTE 8
boolEndGame BYTE 0
boolreset BYTE 0

word0 BYTE "typing", 0																	;Words used for the typing game
word1 BYTE "tutor", 0
word2 BYTE "pasadena", 0
word3 BYTE "random", 0
word4 BYTE "accuracy", 0
word5 BYTE "java", 0
word6 BYTE "endianness", 0
word7 BYTE "assembly", 0
word8 BYTE "cplusplus", 0
word9 BYTE "doubleword", 0
word10 BYTE "quadword", 0
word11 BYTE "hardcodedtext", 0
word12 BYTE "computerscience", 0
word13 BYTE "python", 0

numCorrectChars DWORD 0
numWrongChars DWORD 0
numCharsTyped DWORD 0

randomWord BYTE 30 dup(0)
randomWordLength BYTE 0

chosenSentence WORD 90 dup(0)
chosenSentenceLength WORD 0

correct WORD 30 dup(0)
correctLength WORD 0

wrong BYTE 30 dup(0)
wrongLength BYTE 0


row BYTE 1
col BYTE 0


stats1 BYTE "Accuracy:", 0
stats2 BYTE "WPM:", 0
stats3 BYTE "Correct words:", 0
stats4 BYTE "Mistakes:", 0


.code
main PROC
	Top:																;Initial setup of the game and when the esc button is pressed

	call clrscr													
	mov eax, 0
	mov ebx, 0
	mov ecx, 0
	mov edx, 0
	mov esi, 0
	mov boolReset, 0
	call gotoxy
	
	mov row, 1
	call Reset															;Resets and sets the varaibles to their initial values

	
	call WelcomeMessage													;Displays the initial welcome message

	call ReadInt														;User input allows the user to choose a game from the menu

	call Clrscr															;Clears the console to proceed
	
	cmp al, 1															;If OPTION 1 was chosen jump to TypingTestProgram
	je TypingTestProgram

	cmp al, 3															;If OPTION 3 was chosen jump to Stats
	je Stats

	call InitialSetup
	
	call RandomWordSelection											;Chooses a random word to start off

	

	mov edx, 0															;Sets edx to 0 for gotoxy
	call RandomizeCols
	mov dl, col															;Sets dl to the col variable so that the initial word is at the correct column
	call gotoxy

	mov edx, OFFSET randomWord											;Offsets edx to the chosen random word
	call WriteString													;Prints the chosen random word to the screen
	
	mov ecx, 60										;Loop counter

	L1:
	;call Drop
	call Compare									;Calls the Compare procedure which updates the correct characters and the remaining characters
	call ClearPreviousLine
	movzx ebx, randomWordLength						
	cmp esi, ebx
	jne Continue									;If the amount of words typed is not equal to the length of the random word, continue									
	call ClearCurrentLine							;Clear the current word to prepare for the next chosen random word

	
	call Reset										;Resets the random word, variable values, positions, etc.

	call RandomWordSelection						;Calls the RandomWordSelection which chooses a new random word
	call RandomizeCols

	mov row, 1										;Resets the row variable
	mov edx, 0										;Sets edx to 0 for gotoxy
	mov dl, col										;Sets dl to the col variable so that the initial word is at the correct column
	call gotoxy

	mov edx, OFFSET randomWord						;Offsets edx to the chosen random word
	call WriteString								;Prints the new random word to the screen

	
	mov ecx, 60										;For every new random word, the loop counter is reset to 30
	mov esi, 0										;For every new random word, esi is reset to 0

	Continue:
	cmp boolEndGame, 1
	je EndProgram

	;push eax
	mov eax, DELAYMSECONDS
	call Delay

	cmp boolReset, 1
	je Top
	;pop eax
	loop L1								

	EndProgram:
	call GameOver
	jmp ExitProcessJump


	TypingTestProgram:
	mov row, 0
	;call gotoxy
	call TypingTest

	cmp boolReset, 1
	je Top
	jmp ExitProcessJump

	Stats:
	call ShowStats
	jmp ExitProcessJump


	ExitProcessJump:
	INVOKE ExitProcess, 0
main ENDP

WelcomeMessage PROC
	mov edx, OFFSET str1
	call WriteString

	mov edx, OFFSET newline
	call WriteString
	call WriteString

	mov edx, OFFSET str2
	call WriteString

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET str3
	call WriteString

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET str4
	call WriteString

	mov edx, OFFSET newline
	call WriteString
	ret
WelcomeMessage ENDP

Compare PROC
	mov edx, esi							;esi/edx will serve as the column position for gotoxy to update the correct and remainding characters
	mov dh, row								;The row for gotoxy is set here
	cmp dh, ENDLINE

	je ToggleEndGame
	add dl, col
	
	call GotoXY								;Position row, 0
	call ReadKey							;Reads from the keyboard
	jz NoInput
	
	cmp al, 27
	jne ContinueProc
	mov boolReset, 1


	ContinueProc:
	cmp al, randomWord[esi]					;If they match, the zero flag will be set
	jne NotCorrect							;Jump to NotCorrect if the character typed does not equal the character of the random word
	
	push eax								;Preserves the character that was typed

	mov eax, 2								;2 is green

	call SetTextColor						;Sets the text color to green to indicate the correct characters typed


	pop eax									;Restores character typed

	mov BYTE PTR correct[esi], al					;Appends correct character at index esi of the "correct" string
	inc correctLength						;Increments the length of the "correct" string
	
	mov edx, 0								;Moves edx to the original column position to print the "correct" string
	mov dh, row
	add dl, col
	call gotoxy
	mov edx, OFFSET correct					;Offsets edx to print the contents of the "correct" string
	call WriteString						;Prints the "correct" string over the original string


	mov eax, 15					
	call SetTextColor						;Sets the text color to white

	movzx edx, correctLength				;Offsets edx by the correctLength to properly print the remaining characters
	mov dh, row
	add dl, col
	call gotoxy

	mov edx, OFFSET randomWord				;Offsets edx into the original string
	add edx, DWORD PTR correctLength		;Adds the length of the "correct" string to edx. This will print the remaining characters of the string

	call WriteString						;Writes the remaining character of the randomWord string

	inc esi									;Incrememnts esi to move onto the next character
	inc numCorrectChars						;Increments the amount of correct chars typed. This variable is not reset and remains until the program ends
	inc numCharsTyped						;Increments the number of characters typed, no matter if correct or wrong
	jmp Return								;Jumps to return to exit the procedure

	NotCorrect:								;This block of code executes when the character typed does not equal the character from the randomWord string
											;It will print the correct string then the wrong string and then the rest of the characters
	;STILL NEEDS FIXING


	push eax								;Preserves the character that was typed
	mov eax, 2								;2 is green
	call SetTextColor						;Sets the text color to green to indicate the correct characters typed
	pop eax									;Restores wrong character typed
	mov edx, 0								;Moves edx to the original column position to print the "correct" string
	mov dh, row
	add dl, col
	call gotoxy
	mov edx, OFFSET correct					;Offsets edx to print the contents of the "correct" string
	call WriteString						;Prints the "correct" string over the original string

	push eax								;Preserves the character that was typed
	mov eax, RED							;4 is red
	call SetTextColor						;Sets the text color to red to indicate the wrong character typed
	pop eax									;Restores the incorrect character typed
	call WriteChar							;Prints the incorrect character in red

	movzx edx, correctLength
	mov dh, row
	add dl, col
	call gotoxy
	mov edx, OFFSET wrong					;Honestly I don't know what this does. It just works
	add edx, DWORD PTR wrong				;Same goes for this
		

	call WriteString						;Writes the wrong characters after the correct characters

	mov eax, 15
	call SetTextColor
	movzx edx, correctLength				;Offsets edx to the correct length
	inc edx									;Adds one to edx to account for the incorrect character
	mov dh, row
	add dl, col
	call gotoxy

	mov edx, OFFSET randomWord				;Offsets edx into the original string
	add edx, DWORD PTR correctLength		;Adds the length of the correct string
	inc edx									;Adds one to edx to account for the incorrect character
	call WriteString						;Writes the remaining character of the randomWord string
	inc numWrongChars						;Increments the amount of wrong chars typed. This variable is not reset and remains until the program ends
	inc numCharsTyped						;Increments the number of characters typed, no matter if correct or wrong
	
	jmp Return								;Jumps to return to exit the procedure

	ToggleEndGame:
	mov boolEndGame, 1
	jmp Return

NoInput:
	push eax								;Preserves the character that was typed
	mov eax, 2								;2 is green
	call SetTextColor						;Sets the text color to green to indicate the correct characters typed
	pop eax									;Restores wrong character typed
	mov edx, 0								;Moves edx to the original column position to print the "correct" string
	mov dh, row
	add dl, col
	call gotoxy
	mov edx, OFFSET correct					;Offsets edx to print the contents of the "correct" string
	call WriteString

	push eax								;Preserves the character that was typed
	mov eax, RED							;4 is red
	call SetTextColor						;Sets the text color to red to indicate the wrong character typed
	pop eax									;Restores the incorrect character typed
	call WriteChar							;Prints the incorrect character in red

	movzx edx, correctLength
	mov dh, row
	add dl, col
	call gotoxy
	mov edx, OFFSET wrong					;Honestly I don't know what this does. It just works
	add edx, DWORD PTR wrong				;Same goes for this
		

	call WriteString						;Writes the wrong characters after the correct characters




	mov eax, 15					
	call SetTextColor						;Sets the text color to white

	movzx edx, correctLength				;Offsets edx by the correctLength to properly print the remaining characters
	mov dh, row
	add dl, col
	call gotoxy

	mov edx, OFFSET randomWord				;Offsets edx into the original string
	add edx, DWORD PTR correctLength		;Adds the length of the "correct" string to edx. This will print the remaining characters of the string

	call WriteString						;Writes the remaining character of the randomWord string

	;inc esi									;Incrememnts esi to move onto the next character
	;inc numCorrectChars						;Increments the amount of correct chars typed. This variable is not reset and remains until the program ends
	;inc numCharsTyped						;Increments the number of characters typed, no matter if correct or wrong

	jmp Return

Return:
	inc row
	ret


Compare ENDP

ShowStats PROC
	mov edx, 0
	call gotoxy
	mov edx, OFFSET stats1
	call WriteString

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET stats2
	call WriteString

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET stats3
	call WriteString

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET stats4
	call WriteString


ShowStats ENDP

InitialSetup PROC
	mov edx, 0
	mov dh, ENDLINE
	;dec dh
	call GotoXY

	mov al, 45
	mov ecx, 120

	PrintLine:
	call WriteChar
	loop PrintLine

	ret
InitialSetup ENDP


;The Reset PROC resets all of the varaibles to restart the program
Reset PROC
	mov ecx, 30										;Moves 30 into ecx (length of random word and correct/wrong word string) to clear the randomWord/correct/wrong array
	
	mov esi, 0

	Clear:											;Clears the randomWord/correct array to prepare for the next chosen random word
	
	mov randomWord[esi], 0							;Sets the element of randomWord at index esi to 0
	mov correct[esi], 0								;Sets the element of correct at index esi to 0
	mov wrong[esi], 0								;Sets the element of wrong at index esi to 0
	inc esi										
	loop Clear								

	mov correctLength, 0							;Resets the correctLength variable
	mov randomWordLength, 0							;Resets the randomWordLength variable
	mov wrongLength, 0								;Resets the wrongLength variable

	mov numCorrectChars, 0
	mov numWrongChars, 0
	mov numCharsTyped, 0

	call ResetSentence
	ret
Reset ENDP

GameOver PROC
	mov edx, 0
	call gotoxy
	mov edx, OFFSET str5
	call WriteString

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET str6
	call WriteString

	mov eax, numCorrectChars
	call WriteInt

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET str7
	call WriteString

	mov eax, numWrongChars
	call WriteInt

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET str8
	call WriteString

	mov eax, numCharsTyped
	call WriteInt

	mov edx, OFFSET newline
	call WriteString

	mov edx, OFFSET str9
	call WriteString

	mov eax, numCorrectChars
	mov ebx, 100
	mul ebx

	mov ebx, numCharsTyped
	div ebx

	call WriteInt

	mov al, 37
	call WriteChar

	mov edx, OFFSET newline
	call WriteString

	ret
GameOver ENDP


Drop PROC

	

	ret
Drop ENDP


;The ClearPreviousLine procedure clears the previous line once the word drops.
;This procedure is called after the compare procedure.
ClearPreviousLine PROC

	
	push eax					;Pushes the registers to preserve them
	push ebx
	push ecx
	push edx

	mov al, 32					;32 (in decimal) is space in the ascii table. The space character is used to clear the characters

	mov edx, 0
	mov dh, row					;Sets dh to the current row
	dec dh						;Decrements dh twice to set gotoxy to the proper positon.
	dec dh						;Decrementing once will delete the current row instead
	call Gotoxy

	mov ecx, 120					;Loops 120 times (hardcoded)
	DeletePreviousLine:
	call WriteChar				;Prints the space characters on top of the characters from the previous line
	loop DeletePreviousLine

	pop eax						;Pops and restores the registers
	pop ebx
	pop ecx
	pop edx

	ret
ClearPreviousLine ENDP

ClearCurrentLine PROC

	push eax					;Pushes the registers to preserve them
	push ebx
	push ecx
	push edx

	mov al, 32					;32 (in decimal) is space in the ascii table. The space character is used to clear the characters

	mov edx, 0
	mov dh, row					;Sets dh to the current row
	dec dh						;Decrements dh twice to set gotoxy to the proper positon.
	;dec dh						;Decrementing once will delete the current row instead
	call Gotoxy

	mov ecx, 120					;Loops 120 times (hardcoded)
	DeleteCurrentLine:
	call WriteChar				;Prints the space characters on top of the characters from the previous line
	loop DeleteCurrentLine

	pop eax						;Pops and restores the registers
	pop ebx
	pop ecx
	pop edx

	ret
ClearCurrentLine ENDP

;RandomWordSelection Procedures

;Description: The RandomWordSelection procedure gives a random word from the 10 word variables that are hardcoded 
;It generates a random number between 0 and 9.
;The word given varies from the random number generated.
;The chosen word issaved in the "randomWord" variable.
;The length of the chose word is saved in the "randomWordLength" variable. It is saved as LENGTHOF randomWord - 1.

RandomWordSelection PROC
	mov eax, 0
	mov eax, 14
	call RandomRange

	cmp eax, 0
	jz CaseWord0

	cmp eax, 1
	jz CaseWord1

	cmp eax, 2
	jz CaseWord2

	cmp eax, 3
	jz CaseWord3

	cmp eax, 4
	jz CaseWord4

	cmp eax, 5
	jz CaseWord5

	cmp eax, 6
	jz CaseWord6

	cmp eax, 7
	jz CaseWord7

	cmp eax, 8
	jz CaseWord8

	cmp eax, 9
	jz CaseWord9

	cmp eax, 10
	jz CaseWord10

	cmp eax, 11
	jz CaseWord11

	cmp eax, 12
	jz CaseWord12

	cmp eax, 13
	jz CaseWord13

CaseWord0:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word0
	mov randomWordLength, LENGTHOF word0


Word0Loop:
	mov al, word0[esi]
	mov randomWord[esi], al
	inc esi
	loop Word0Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord1:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word1
	mov randomWordLength, LENGTHOF word1



Word1Loop:
	mov al, word1[esi]
	mov randomWord[esi], al
	inc esi
	loop Word1Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord2:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word2
	mov randomWordLength, LENGTHOF word2



Word2Loop:
	mov al, word2[esi]
	mov randomWord[esi], al
	inc esi
	loop Word2Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord3:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word3
	mov randomWordLength, LENGTHOF word3



Word3Loop:
	mov al, word3[esi]
	mov randomWord[esi], al
	inc esi
	loop Word3Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord4:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word4
	mov randomWordLength, LENGTHOF word4



Word4Loop:
	mov al, word4[esi]
	mov randomWord[esi], al
	inc esi
	loop Word4Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord5:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word5
	mov randomWordLength, LENGTHOF word5



Word5Loop:
	mov al, word5[esi]
	mov randomWord[esi], al
	inc esi
	loop Word5Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord6:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word6
	mov randomWordLength, LENGTHOF word6



Word6Loop:
	mov al, word6[esi]
	mov randomWord[esi], al
	inc esi
	loop Word6Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord7:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word7
	mov randomWordLength, LENGTHOF word7



Word7Loop:
	mov al, word7[esi]
	mov randomWord[esi], al
	inc esi
	loop Word7Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord8:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word8
	mov randomWordLength, LENGTHOF word8



Word8Loop:
	mov al, word8[esi]
	mov randomWord[esi], al
	inc esi
	loop Word8Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord9:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word9
	mov randomWordLength, LENGTHOF word9



Word9Loop:
	mov al, word9[esi]
	mov randomWord[esi], al
	inc esi
	loop Word9Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord


CaseWord10:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word10
	mov randomWordLength, LENGTHOF word10



Word10Loop:
	mov al, word10[esi]
	mov randomWord[esi], al
	inc esi
	loop Word10Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord11:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word11
	mov randomWordLength, LENGTHOF word11



Word11Loop:
	mov al, word11[esi]
	mov randomWord[esi], al
	inc esi
	loop Word11Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord12:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word12
	mov randomWordLength, LENGTHOF word12



Word12Loop:
	mov al, word12[esi]
	mov randomWord[esi], al
	inc esi
	loop Word12Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseWord13:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF word13
	mov randomWordLength, LENGTHOF word13



Word13Loop:
	mov al, word13[esi]
	mov randomWord[esi], al
	inc esi
	loop Word13Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord
	

ReturnRandomWord:
	dec RandomWordLength
	
	ret
RandomWordSelection ENDP

RandomizeCols PROC
	push eax

	mov eax, 100
	call RandomRange
	mov col, al

	pop eax
	ret
RandomizeCols ENDP


TypingTest PROC

	mov edx, 0										;Sets edx to 0 for gotoxy
	call gotoxy

	mov eax, 0
	call ChooseNextSentence
	mov edx, OFFSET chosenSentence						;Offsets edx to the chosen random word
	call WriteString								;Prints the chosen random word to the screen
	
	mov ecx, 150	

	Paragraph:

	call CompareParagraph

	movzx ebx, chosenSentenceLength						
	cmp esi, ebx
	jne ContinueSentence

	call ResetSentence
	call ChooseNextSentence
	mov edx, 0
	add row, 1
	mov dh, row
	call gotoxy
	mov edx, OFFSET chosenSentence						;Offsets edx to the chosen random word
	call WriteString								;Prints the new random word to the screen

	
	mov ecx, 150									;For every new random word, the loop counter is reset to 30
	mov esi, 0


	ContinueSentence:

	cmp boolReset, 1
	je EndLoop
	loop Paragraph

	EndLoop:
	ret
TypingTest ENDP



CompareParagraph PROC
	mov edx, esi							;esi/edx will serve as the column position for gotoxy to update the correct and remainding characters
	mov dh, row								;The row for gotoxy is set here
	
	call GotoXY								;Position row, 0
	call ReadChar							;Reads from the keyboard

	cmp al, 27
	jne ContinueProc
	mov boolReset, 1


	ContinueProc:
	cmp al, BYTE PTR chosenSentence[esi]						;If they match, the zero flag will be set
	jne NotCorrectSentence							;Jump to NotCorrect if the character typed does not equal the character of the random word
	
	push eax								;Preserves the character that was typed

	mov eax, 2								;2 is green

	call SetTextColor						;Sets the text color to green to indicate the correct characters typed


	pop eax									;Restores character typed

	mov BYTE PTR correct[esi], al					;Appends correct character at index esi of the "correct" string
	inc correctLength						;Increments the length of the "correct" string
	
	mov edx, 0								;Moves edx to the original column position to print the "correct" string
	mov dh, row
	call gotoxy
	mov edx, OFFSET correct					;Offsets edx to print the contents of the "correct" string
	call WriteString						;Prints the "correct" string over the original string


	mov eax, 15					
	call SetTextColor						;Sets the text color to white

	movzx edx, correctLength				;Offsets edx by the correctLength to properly print the remaining characters
	mov dh, row
	call gotoxy

	mov edx, OFFSET chosenSentence					;Offsets edx into the original string
	add edx, DWORD PTR correctLength		;Adds the length of the "correct" string to edx. This will print the remaining characters of the string

	call WriteString						;Writes the remaining character of the randomWord string

	inc esi									;Incrememnts esi to move onto the next character
	inc numCorrectChars						;Increments the amount of correct chars typed. This variable is not reset and remains until the program ends
	inc numCharsTyped						;Increments the number of characters typed, no matter if correct or wrong
	jmp ReturnParagraph						;Jumps to return to exit the procedure

	NotCorrectSentence:						;This block of code executes when the character typed does not equal the character from the randomWord string
											;It will print the correct string then the wrong string and then the rest of the characters
	;STILL NEEDS FIXING


	push eax								;Preserves the character that was typed
	mov eax, 2								;2 is green
	call SetTextColor						;Sets the text color to green to indicate the correct characters typed
	pop eax									;Restores wrong character typed
	mov edx, 0								;Moves edx to the original column position to print the "correct" string
	mov dh, row
	call gotoxy
	mov edx, OFFSET correct					;Offsets edx to print the contents of the "correct" string
	call WriteString						;Prints the "correct" string over the original string

	push eax								;Preserves the character that was typed
	mov eax, RED							;4 is red
	call SetTextColor						;Sets the text color to red to indicate the wrong character typed
	pop eax									;Restores the incorrect character typed
	call WriteChar							;Prints the incorrect character in red

	movzx edx, correctLength
	mov dh, row
	call gotoxy
	mov edx, OFFSET wrong					;Honestly I don't know what this does. It just works
	add edx, DWORD PTR wrong				;Same goes for this
		

	call WriteString						;Writes the wrong characters after the correct characters

	mov eax, 15
	call SetTextColor
	movzx edx, correctLength				;Offsets edx to the correct length
	inc edx									;Adds one to edx to account for the incorrect character
	mov dh, row
	call gotoxy

	mov edx, OFFSET chosenSentence					;Offsets edx into the original string
	add edx, DWORD PTR correctLength		;Adds the length of the correct string
	inc edx									;Adds one to edx to account for the incorrect character
	call WriteString						;Writes the remaining character of the randomWord string
	inc numWrongChars						;Increments the amount of wrong chars typed. This variable is not reset and remains until the program ends
	inc numCharsTyped						;Increments the number of characters typed, no matter if correct or wrong
	
	jmp ReturnParagraph						;Jumps to return to exit the procedure

	


ReturnParagraph:
	ret


CompareParagraph ENDP

ChooseNextSentence PROC
	movzx eax, sentenceIndex
	

	cmp eax, 0
	jz CaseSentence10

	cmp eax, 1
	jz CaseSentence11

	cmp eax, 2
	jz CaseSentence12

	cmp eax, 3
	jz CaseSentence13

	cmp eax, 4
	jz CaseSentence14

	cmp eax, 5
	jz CaseSentence15

	cmp eax, 6
	jz CaseSentence16

	cmp eax, 7
	jz CaseSentence17


CaseSentence10:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str10
	mov chosenSentenceLength, LENGTHOF str10


Word0Loop:
	mov al, str10[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word0Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence11:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str11
	mov chosenSentenceLength, LENGTHOF str11



Word1Loop:
	mov al, str11[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word1Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence12:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str12
	mov chosenSentenceLength, LENGTHOF str12



Word2Loop:
	mov al, str12[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word2Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence13:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str13
	mov chosenSentenceLength, LENGTHOF str13



Word3Loop:
	mov al, str13[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word3Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence14:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str14
	mov chosenSentenceLength, LENGTHOF str14



Word4Loop:
	mov al, str14[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word4Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence15:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str15
	mov chosenSentenceLength, LENGTHOF str15



Word5Loop:
	mov al, str15[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word5Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence16:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str16
	mov chosenSentenceLength, LENGTHOF str16



Word6Loop:
	mov al, str16[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word6Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord

CaseSentence17:
	push ecx
	push esi

	mov ecx, 0
	mov esi, 0
	mov ecx, LENGTHOF str17
	mov chosenSentenceLength, LENGTHOF str17



Word7Loop:
	mov al, str17[esi]
	mov BYTE PTR chosenSentence[esi], al
	inc esi
	loop Word7Loop

	pop ecx
	pop esi
	jmp ReturnRandomWord
	

ReturnRandomWord:
	dec chosenSentenceLength
	inc sentenceindex
	
	ret
ChooseNextSentence ENDP



ResetSentence PROC
	mov ecx, 150									;Moves 30 into ecx (length of random word and correct/wrong word string) to clear the randomWord/correct/wrong array
	
	mov esi, 0

	Clear:											;Clears the randomWord/correct array to prepare for the next chosen random word
	
	mov chosenSentence[esi], 0							;Sets the element of randomWord at index esi to 0
	mov correct[esi], 0								;Sets the element of correct at index esi to 0
	mov wrong[esi], 0								;Sets the element of wrong at index esi to 0
	inc esi										
	loop Clear								

	mov correctLength, 0							;Resets the correctLength variable
	mov chosenSentenceLength, 0							;Resets the randomWordLength variable
	mov wrongLength, 0								;Resets the wrongLength variable
	mov sentenceIndex, 0
	ret
ResetSentence ENDP





END main



;FOR 32-bit
;.386
;.model flat, stdcall
;.stack 4096

;ExitProcess PROTO,
;dwExitCode:DWORD

;INCLUDE Irvine32.inc

;.data

;.code
;main PROC
	
;	INVOKE ExitProcess, 0
;main ENDP
;END main



;FOR 64-bit
;.data
	
;.code
;main PROC
	

;	ret
;main ENDP

;END