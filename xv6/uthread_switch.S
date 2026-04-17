.text
.globl thread_switch
thread_switch:

    /* [1단계] 현재 스레드의 상태 저장 */
    pushal                      # 1. 현재 CPU의 모든 범용 레지스터 값을 현재 스택에 압축해서(push) 저장합니다.
    
    movl current_thread, %eax   # 2. current_thread(현재 스레드 구조체)의 메모리 주소를 eax 레지스터에 가져옵니다.
    movl %esp, (%eax)           # 3. 현재 스택 포인터(esp) 값을 current_thread->sp 에 저장합니다. (다음에 돌아올 때를 대비한 백업)

    /* [2단계] 스택 스위칭 (진짜 교체가 일어나는 마법의 순간!) */
    movl next_thread, %eax      # 4. 다음에 실행할 스레드(next_thread)의 주소를 eax에 가져옵니다.
    movl (%eax), %esp           # 5. next_thread->sp 값을 CPU의 스택 포인터(esp)에 덮어씁니다. 
                                #    !!! 이 순간부터 CPU는 새로운 스레드의 스택을 바라보게 됩니다 !!!

    /* [3단계] 새로운 스레드로 상태 업데이트 및 복원 */
    movl %eax, current_thread   # 6. 이제 next_thread가 현재 스레드가 되었으므로, current_thread 변수를 업데이트합니다.
    
    popal                       # 7. 변경된(새로운) 스택에서 레지스터 값들을 쫙 빼내어(pop) CPU 레지스터에 복원합니다.
    
    ret                         # 8. 스택 최상단에 있는 돌아갈 주소(eip)를 꺼내서 거기로 점프합니다! (새 스레드의 실행 지점)