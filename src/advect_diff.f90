program advect_diff
    use utility
    use problemSetup
    use finiteDifference
    use computeError
    use output
    implicit none

    real(fp) :: time, l1_diff
    integer :: step
    logical :: converged
    real(fp), allocatable :: u_prev(:)
    integer :: snapshot_index = 1
    character(len=50) :: filename
    real(fp) :: targets(4) = (/ 0.2_fp, 0.5_fp, 0.8_fp, 1.0_fp /)

    ! Initialization
    call initialize()

    ! Allocate u_prev locally (must be after initialize so N is set)
    allocate(u_prev(0:N+1))

    time = 0.0_fp
    step = 0
    converged = .false.

    ! Write the initial state
    call write_data("solution_start.dat")

    if (save_snapshots) then
         call write_data('snapshot_0.dat')
    endif

    ! Time Loop
    do while (time < tmax .and. .not. converged)
        ! Store Previous State
        u_prev = u

        ! Select Solver
        if (kappa > 0.0_fp) then
            call solve_diffusion()
        else
            ! Use the scheme specified in simulation.init
            call solve_advection(scheme)
        end if

        ! Update Time
        time = time + dt
        step = step + 1

        ! Steady State Check (Diffusion Only)
        if (kappa > 0.0_fp) then
            l1_diff = compute_l1_diff(u, u_prev, N, dt)
            if (l1_diff < 1.0e-6_fp) then
                converged = .true.
                print *, "Steady state reached at time: ", time
            end if
        end if

        ! Progress
        if (mod(step, 100) == 0) then
            print *, "Step: ", step, " Time: ", time
        end if
        if (save_snapshots .and. snapshot_index <= 4) then
            if (time >= targets(snapshot_index) * tmax) then
                ! Use I0 format to prevent spaces in filenames
                write(filename, '("snapshot_", I0, ".dat")') snapshot_index
                call write_data(trim(filename))
                snapshot_index = snapshot_index + 1
            end if
        end if
    end do

    ! Final Output
    call write_data("solution_final.dat")
    print *, "Simulation Complete. Final time: ", time

end program advect_diff
