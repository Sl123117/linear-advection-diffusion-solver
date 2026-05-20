module output
    use utility, only : fp
    use problemSetup, only : x, u, N
    implicit none

contains

    subroutine write_data(filename)
        character(len=*), intent(in) :: filename
        integer :: i, unit_num

        unit_num = 20
        open(unit=unit_num, file=filename, status='replace', action='write')

        do i = 0, N + 1
            write(unit_num, *) x(i), u(i)
        end do

        close(unit_num)

    end subroutine write_data

end module output
