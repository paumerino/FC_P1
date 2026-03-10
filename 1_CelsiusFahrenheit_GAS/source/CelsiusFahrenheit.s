@;----------------------------------------------------------------
@;  CelsiusFahrenheit.s: rutines de conversió de temperatura en 
@;						 format Q13 (Coma Fixa 1:18:13). 
@;----------------------------------------------------------------
@;	santiago.romani@urv.cat
@;	pere.millan@urv.cat
@;	(Març 2021, Març 2022, Març 2023, Febrer 2024)
@;----------------------------------------------------------------
@;	Programador/a 1: pau.merino@estudiants.urv.cat
@;	Programador/a 2: deneb.filella@estudiants.urv.cat
@;----------------------------------------------------------------*/

.include "Q13.i"


.text
		.align 2
		.arm


@; Celsius2Fahrenheit(): converteix una temperatura en graus Celsius a la
@;						temperatura equivalent en graus Fahrenheit, utilitzant
@;						valors codificats en Coma Fixa 1:18:13.
@;	Entrada:
@;		input 	-> R0
@;	Sortida:
@;		R0 		-> output = (input * 9/5) + 32.0;
	.global Celsius2Fahrenheit
Celsius2Fahrenheit:
		push {r1-r3, lr}			@; reserva de r1 a r4 i lr a la pila
		
			ldr r1, =0x399A			@; 9/5 codificat a Q13 (14746)
			smull r2, r3, r0, r1	@; r0 * r1, resultat en r2:r3 (64 bits)
			
			mov r3, r3, lsl #19		@; desplacem lògicament a la esquerra 19 bits de r3
			mov r2, r2, lsr #13		@; desplacem lògicament a la dreta 13 bits de r2
			
			orr r2, r2, r3			@; combinem r2 i r3
			
			add r0, r2, #0x40000	@; 32 *  = 32 * 8192
		
		pop {r1-r3, pc}				@; restaura de r1 a r4 i retorna 



@; Fahrenheit2Celsius(): converteix una temperatura en graus Fahrenheit a la
@;						temperatura equivalent en graus Celsius, utilitzant
@;						valors codificats en Coma Fixa 1:18:13.
@;	Entrada:
@;		input 	-> R0
@;	Sortida:
@;		R0 		-> output = (input - 32.0) * 5/9;
	.global Fahrenheit2Celsius
Fahrenheit2Celsius:
		push {r1-r4, lr}			@; reserva de r1 a r4 i lr a la pila
		
			ldr r1, =0x11C7			@; 5/9 * Q13 (4551)
			sub r2, r0, #0x40000	@; r2 = input - 32 (codificat)
			smull r3, r4, r2, r1	@; r2 * r1, resultat en r3:r4 (64 bits)
			
			mov r4, r4, lsl #19		@; desplacem lògicament a la esquerra 19 bits de r4
			mov r3, r3, lsr #13		@; desplacem lògicament a la dreta 13 bits de r3
			
			orr r3, r3, r4			@; combinem r3 i r4
			
			mov r0, r3				@; coloquem el resultat en r0 per retornar-lo
		
		
		pop {r1-r4, pc}				@; restaura de r1 a r4 i retorna 

.end
