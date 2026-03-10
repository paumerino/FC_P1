@;|	----------------------------------------------------------------
@;|	"avgmaxmintemp.c": rutines de càlcul de valors mitjans, màxims
@;|	i mínims d'una taula de temperatures, expressades en graus
@;|	Celsius o Fahrenheit, en format Q13 (coma fixa 1:18:13).
@;| ----------------------------------------------------------------
@;|	santiago.romani@urv.cat
@;|	pere.millan@urv.cat
@;|	(Abril 2021, Març 2022, Març 2023, Març 2024)
@;| ----------------------------------------------------------------
@;|	Programador/a 1: pau.merino@estudiants.urv.cat
@;|	Programador/a 2: deneb.filella@estudiants.urv.cat
@;| ----------------------------------------------------------------*/

.include "avgmaxmintemp.i"

.bss
		.align 2
	quo:	.space 4
	res:	.space 4
	
@;|	avgmaxmin_city(): calcula la temperatura mitjana, màxima i mínima d'una
@;|				ciutat d'una taula de temperatures, amb una fila per ciutat i
@;|				una columna per mes, expressades en graus Celsius en format
@;|				Q13.
@;|	Paràmetres:
@;|		ttemp[][12]	->	taula de temperatures, amb 12 columnes i nrows files -> r0
@;|		nrows		->	número de files de la taula							 -> r1
@;|		id_city		->	índex de la fila (ciutat) a processar				 -> r2
@;|		*mmres		->	adreça de l'estructura t_maxmin que retornarà els    -> r3
@;|						resultats de temperatures màximes i mínimes
@;|	Resultat:	temperatura mitjana, expressada en graus Celsius, en format Q13.*/	
	
.text
	.align 2
	.arm
	.global avgmaxmin_city

avgmaxmin_city:
	
	push {r4-r12, lr}

		mov r4, #0                          @; idmin =0
		mov r5, #0                          @; idmax =0
		mov r12, #12                        @; guardem el valor 12 per després fer la comparació 
		mul r6, r2, r12                     @; accés a la matriu (r6 = 0 + id_city * 12) 
		ldr r7, [r0, r6, lsl #2]            @; avg (r7) = ttemp[id_city][0] (lsl #2 perquè estem treballant amb words)
		mov r8, r7                          @; max = avg
		mov r9, r7                          @; min = avg
		mov r10, #1                         @; i = 1
	.Lfor:
		cmp r10, #12                        @; comparem per sortir del bucle (i < 12)
		bhs .Lfor_final
											@; cos del for
		add r12, r6, r10                    @; posició de la taula + i (avançar posicions a la taula)
		ldr r11, [r0, r12, lsl #2]          @; tvar (r11) = ttemp[id_city][i]
		add r7, r7, r11                     @; avg += tvar
	.Lif1:
		cmp r11 , r8						@; comparem tvar amb max
		ble .Lif2							@; si tvar <= max saltem al if2
											@; cos del condicional 1
		mov r8, r11							@; max = tvar
		mov r5, r10     				    @; idmax = i
	.Lif2:
		cmp r11 , r9						@; comparem tvar amb min
		bge .Lif2_final						@; si tvar >= min saltem al final del condicional 2
											@; cos del condicional 2
		mov r9, r11							@; min = tvar
		mov r4, r10							@; idmin = i
	.Lif2_final:
		add r10, #1							@; i++
		b .Lfor 							@; tornem a començar el for a la següent posició de la taula
	.Lfor_final: 
	
		
		@; transferir mínim i màxim en Celsius 
		
		str r9, [r3, #MM_TMINC]				@; emmagatzemem en memòria el valor de la temperatura mínima en Celsius
		str r8, [r3, #MM_TMAXC]				@; emmagatzemem en memòria el valor de la temperatura màxima en Celsius
		
		@; transferir mínim i màxim en Fahrenheit 
		
		mov r0, r9							@; copiem a r0 la temperatura mínima de tota la matriu
		bl Celsius2Fahrenheit				@; cridem la rutina Celsius2Fahrenheit per transformar la temperatura a Fahrenheit
		str r0, [r3, #MM_TMINF]				@; emmagatzemem en memòria el valor de la temperatura mínima en Fahrenheit
		
		mov r0, r8							@; copiem a r0 la temperatura màxima de tota la matriu
		bl Celsius2Fahrenheit				@; cridem la rutina Celsius2Fahrenheit per transformar la temperatura a Fahrenheit
		str r0, [r3, #MM_TMAXF]				@; emmagatzemem en memòria el valor de la temperatura màxima en Fahrenheit
		
		@; transferir els índex del mínim i màxim 
		
		strh r4, [r3, #MM_IDMIN]			@; emmagatzema en memòria el valor de idmin
		strh r5, [r3, #MM_IDMAX]			@; emmagatzema en memòria el valor de idmax
		
		@; comprovació per veure si el número és negatiu
		
		mov r0, r7							@; divident = avg
		mov r6, r7							@; r6 = avg original
		cmp r0, #0							@; comparem avg amb 0 per veure si és negatiu
		bge .Ldivisió						@; si avg >= 0, saltem a fer la divisió (podem treballar amb el nombre positiu)
		rsb r0, r6, #0						@; passem avg a valor absolut per poder fer la divisió
		
		@; un cop comprovat el número realitzem la divisió
		
	.Ldivisió:
											@; numerador -> r0 (numerador = avg)
		mov r1, #12							@; divisor = 12
		ldr r2, =quo						
		ldr r3, =res
		bl div_mod
		ldr r0, [r2]						@; r0 emmagatzema el resultat de la divisió
		cmp r6, #0							@; passem avg a negatiu si avg original < 0	
		bge .Ldivneg
		rsb r0, r0, #0						@; passem el resultat de la divisió a negatiu si avg original és negatiu
	.Ldivneg:	
	pop {r4-r12, pc}
	
@;| avgmaxmin_month(): calcula la temperatura mitjana, màxima i mínima d'un mes
@;|				d'una taula de temperatures, amb una fila per ciutat i una
@;|				columna per mes, expressades en graus Celsius en format Q13.
@;|	Paràmetres:
@;|		ttemp[][12]	->	taula de temperatures, amb 12 columnes i nrows files -> r0
@;|		nrows		->	número de files de la taula (mínim 1 fila)			 -> r1
@;|		id_month	->	índex de la columna (mes) a processar				 -> r2
@;|		*mmres		->	adreça de l'estructura t_maxmin que retornarà els	 -> r3
@;|						resultats de temperatures màximes i mínimes
@;|	Resultat:	temperatura mitjana, expressada en graus Celsius, en format Q13.
@;|	

.text
	.align 2
	.arm
	.global avgmaxmin_month

avgmaxmin_month:	
	
	push {r4-r12, lr}
	
		mov r4, #0                          @; idmin =0
		mov r5, #0                          @; idmax =0
		ldr r6, [r0, r2, lsl #2]            @; avg (r6) = ttemp[0][id_month] (lsl #2 perquè estem treballant amb words)
		mov r7, r6                          @; max = avg
		mov r8, r6                          @; min = avg                
		mov r9, #1 	                    	@; i = 1
		mov r12, #12						@; guardem el valor 12 per després fer la comparació 
	.Lwhile:
		cmp r9, r1                        	@; i < nrows
		bhs .Lwhile_final
											@; cos del while
		mla r10, r9, r12, r2				@; multipliquem i * NC i li afegim id_month ((i * NC) + id_month). Així ens podem moure per la taula
		ldr r11, [r0, r10, lsl #2]          @; tvar (r11) = ttemp[i][id_month]
		add r6, r11                     	@; avg += tvar
	.Lif3:
		cmp r11 , r7						@; comparem tvar amb max
		ble .Lif4							@; si tvar <= max saltem al if4
											@; cos del condicional 1
		mov r7, r11							@; max = tvar
		mov r5, r9     				    	@; idmax = i
	.Lif4:
		cmp r11 , r8						@; comparem tvar amb min
		bge .Lif4_final						@; si tvar >= min saltem al final del if4
											@; cos del condicional 2
		mov r8, r11							@; min = tvar
		mov r4, r9							@; idmin = i
	.Lif4_final:
		add r9, #1							@; i++
		b .Lwhile 							@; tornem a començar el while a la següent posició de la taula
	.Lwhile_final:
		
		
	
		@; transferir mínim i màxim en Celsius 
		
		str r8, [r3, #MM_TMINC]				@; emmagatzemem en memòria el valor de la temperatura mínima en Celsius
		str r7, [r3, #MM_TMAXC]				@; emmagatzemem en memòria el valor de la temperatura màxima en Celsius
		
		@; transferir mínim i màxim en Fahrenheit 
		
		mov r0, r8							@; copiem a r0 la temperatura mínima de tota la matriu
		bl Celsius2Fahrenheit				@; cridem la rutina Celsius2Fahrenheit per transformar la temperatura a Fahrenheit
		str r0, [r3, #MM_TMINF]				@; emmagatzemem en memòria el valor de la temperatura mínima en Fahrenheit
		
		mov r0, r7							@; copiem a r0 la temperatura màxima de tota la matriu
		bl Celsius2Fahrenheit				@; cridem la rutina Celsius2Fahrenheit per transformar la temperatura a Fahrenheit
		str r0, [r3, #MM_TMAXF]				@; emmagatzemem en memòria el valor de la temperatura màxima en Fahrenheit
		
		@; transferir els índex del mínim i màxim 
		
		strh r4, [r3, #MM_IDMIN]			@; emmagatzema en memòria el valor de idmin
		strh r5, [r3, #MM_IDMAX]			@; emmagatzema en memòria el valor de idmax
		
		@; comprovació per veure si el número és negatiu
		
		mov r0, r6							@; divident = avg
		mov r5, #0							@; asvgNeg = 0
		cmp r0, #0							@; avg < 0
											@; si r0 és major o igual que 0, saltem directes a la divisió ja que podem treballar amb el nombre positiu.
											@; en cas contrari (r0 < 0) li fem el valor absolut.
		bge .Lpassar_absolut
		mov r5, #1							@; avgNeg == 1 (avg negatiu)
	.Lpassar_absolut:
											@; si el booleà = 1, passem tvar a positiu
											@; si el booleà = 0, fem directament la divisió
		cmp r5, #1							@; avgNeg == 1
		bne .Ldivisió_2
		rsb r0, r4, #0						@; tvar = 0 -(-avg)
	.Ldivisió_2:
		ldr r2, =quo
		ldr r3, =res
		
		bl div_mod
		ldr r0, [r2]						@; r0 emmagatzema el resultat de la divisió
		cmp r5, #1							@; mira si hi ha negatiu (avgNeg = 1)
		bne .Lfidivisió_2
		sub r0, r4, r0						@; passem el resultat de la divisió a negatiu si el booleà avgNeg = 1 (ens indica que era negatiu d'abans)
	.Lfidivisió_2:
	pop {r4-r12, pc} 
	