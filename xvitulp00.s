; Autor reseni: Petr Vitula xvitulp00

; Projekt 2 - INP 2024
; Vigenerova sifra na architekture MIPS64

; DATA SEGMENT
                .data
msg:            .asciiz "petrvitula"    ; vstupni zprava
cipher:         .space  31              ; vystupni zasifrovany text
key:            .byte   118,105,116     ; sifrovaci klic ('v'=118, 'i'=105, 't'=116)
direction:      .space  1               ; smer posunu (1 = vpred, 0 = vzad)

params_sys5:    .space  8

; CODE SEGMENT
                .text

; Hlavni funkce programu - implementuje Vigenerovu sifru
; Sifruje vstupni text pomoci klice se stridavym smerem (vpred/vzad)
main:           
                ; Inicializace
                daddi r20, r0, 1        ; r20 = smer (1 = vpred)
                daddi r21, r0, 0        ; r21 = index klice
                daddi r22, r0, msg      ; r22 = adresa vstupni zpravy
                daddi r23, r0, cipher   ; r23 = adresa vystupu
                daddi r24, r0, 0        ; r24 = citac znaku

                ; Kontrola delky vstupniho retezce
                daddi   r13, r0, msg    ; adresa zpravy
length_check:   
                lb      r14, 0(r13)     ; nacti znak
                beqz    r14, start_process  ; pokud je konec retezce, pokracuj
                daddi   r24, r24, 1     ; zvys citac
                daddi   r13, r13, 1     ; dalsi znak
                daddi   r15, r0, 30     ; maximalni delka
                slt     r16, r15, r24   ; pokud delka > 30
                bnez    r16, finish     ; skoc na konec
                j       length_check    ; pokracuj v kontrole delky

start_process:  
                daddi   r24, r0, 0      ; vynuluj citac pro dalsi pouziti
                
process_char:   
                ; Nacteni aktualniho znaku zpravy
                lb      r10, 0(r22)     ; r10 = aktualni znak
                beqz    r10, finish     ; pokud je znak 0, konec

                ; Nacteni aktualniho znaku klice
                daddi   r11, r0, key    ; adresa klice
                dadd    r11, r11, r21   ; + offset
                lb      r12, 0(r11)     ; r12 = znak klice
                
                ; Vypocet posunu
                daddi   r12, r12, -96   ; odecteni 'a' pro ziskani hodnoty posunu
                
                ; Aplikace posunu podle smeru
                beqz    r20, shift_back ; pokud je smer 0, posun vzad

                
; Posune znak dopredu podle klice
; Pri preteceni pres 'z' provede wrap na zacatek abecedy
shift_forward:  ; Posun vpred
                dadd    r10, r10, r12   ; pricteni posunu
                daddi   r13, r0, 122    ; 'z'
                slt     r14, r13, r10   ; pokud je vysledek > 'z'
                beqz    r14, store_char ; pokud neni preteceni
                daddi   r10, r10, -26   ; wrapnuti around
                j       store_char


; Posune znak dozadu podle klice
; Pri podteceni pod 'a' provede wrap na konec abecedy
shift_back:     ; Posun vzad
                dsub    r10, r10, r12   ; odecteni posunu
                daddi   r13, r0, 97     ; 'a'
                slt     r14, r10, r13   ; pokud je vysledek < 'a'
                beqz    r14, store_char ; pokud neni podteceni
                daddi   r10, r10, 26    ; wrapnuti around


; Ulozi zasifrovany znak do vystupniho retezce
; Aktualizuje indexy a smery pro dalsi pruchod
store_char:     ; Ulozeni zasifrovaneho znaku
                sb      r10, 0(r23)     ; ulozeni znaku do vystupu
                
                ; Aktualizace indexu a smeru
                daddi   r21, r21, 1     ; dalsi znak klice
                daddi   r13, r0, 3      ; delka klice
                slt     r14, r21, r13   ; pokud index < delka klice
                bnez    r14, next_char  ; pokracuj na dalsi znak
                daddi   r21, r0, 0      ; reset indexu klice
                

; Pripravi registry pro zpracovani dalsiho znaku
; Zmeni smer sifrovani a posune ukazatele
next_char:      ; Priprava na dalsi znak
                xori    r20, r20, 1     ; zmena smeru (1->0, 0->1)
                daddi   r22, r22, 1     ; dalsi znak zpravy
                daddi   r23, r23, 1     ; dalsi pozice vystupu
                daddi   r24, r24, 1     ; zvyseni citace
                j       process_char


; Ukonci vystupni retezec nulou a vypise vysledek
; Zakonci program
finish:         ; Ukonceni retezce
                sb      r0, 0(r23)      ; ulozeni koncove 0
                
                ; Vypis vysledku
                daddi   r4, r0, cipher  ; adresa zasifrovaneho textu
                jal     print_string    ; vypis pomoci print_string
                
                syscall 0               ; konec programu


; Pomocna funkce pro vypis retezce na vystup
; Vstup v r4: adresa retezce pro vypis
print_string:   ; adresa retezce se ocekava v r4
                sw      r4, params_sys5(r0)
                daddi   r14, r0, params_sys5
                syscall 5
                jr      r31