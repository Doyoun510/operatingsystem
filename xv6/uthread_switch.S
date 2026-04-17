.text
.globl thread_switch

thread_switch:
    # 1. 현재 실행 중인 레지스터 값들을 현재 스레드의 스택에 저장 (Context Save)
    pushal

    # 2. 현재 스택 포인터(%esp)를 current_thread 구조체의 첫 번째 필드(sp)에 저장
    movl current_thread, %eax
    movl %esp, (%eax)

    # 3. 다음 실행할 스레드(next_thread)의 스택 포인터를 %esp 레지스터에 로드
    movl next_thread, %eax
    movl (%eax), %esp

    # 4. current_thread를 차기 스레드로 업데이트
    movl %eax, current_thread

    # 5. 차기 스레드의 스택에 저장되어 있던 레지스터들을 복구 (Context Restore)
    popal

    # 6. 다음 스레드의 실행 지점으로 복귀
    ret