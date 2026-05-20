module computeError
    use utility, only : fp
    implicit none

contains

    function compute_l1_diff(u_curr, u_prev, N, dt) result(l1)
        real(fp), dimension(0:), intent(in) :: u_curr, u_prev
        integer, intent(in) :: N
        real(fp), intent(in) :: dt
        real(fp) :: l1
        integer :: i
        real(fp) :: sum_diff, abs_diff

        sum_diff = 0.0_fp
        do i = 1, N
            abs_diff = abs(u_curr(i) - u_prev(i))
            sum_diff = sum_diff + abs_diff
        end do

        if (abs(dt) > epsilon(0.0_fp)) then
            l1 = sum_diff / (real(N, fp) * dt)
        else
            l1 = 0.0_fp ! Should not happen in normal execution
        end if

    end function compute_l1_diff

end module computeError
