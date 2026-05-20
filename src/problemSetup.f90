module problemSetup
    use utility, only : fp, pi
    use read_initFile, only : read_initFileInt, read_initFileReal, read_initFileLogical
    implicit none

    ! Module Variables
    real(fp), public :: a, kappa, tmax, cfl, dx, dt
    integer, public :: N, ic_type, scheme
    logical, public :: save_snapshots

    real(fp), allocatable, public :: x(:), u(:), u_next(:)

contains

    subroutine initialize()
        integer :: i
        real(fp) :: dt_adv, dt_diff

        ! Read parameters from simulation.init.
        cfl = read_initFileReal("simulation.init", "cfl")
        kappa = read_initFileReal("simulation.init", "kappa")
        tmax = read_initFileReal("simulation.init", "tmax")
        N = read_initFileInt("simulation.init", "N")
        a = read_initFileReal("simulation.init", "a")
        ic_type = read_initFileInt("simulation.init", "ic_type")
        scheme = read_initFileInt("simulation.init", "scheme")
        save_snapshots = read_initFileLogical("simulation.init", "save_snapshots")

        ! Allocation
        ! Bounds 0:N+1
        allocate(x(0:N+1))
        allocate(u(0:N+1))
        allocate(u_next(0:N+1))

        ! Grid Generation
        dx = 1.0_fp / real(N, fp)

        do i = 1, N
            x(i) = (real(i, fp) - 0.5_fp) * dx
        end do

        ! Ghost cells
        x(0) = x(1) - dx
        x(N+1) = x(N) + dx

        ! Initial Conditions
        select case (ic_type)
        case (1) ! Sine Wave
            do i = 0, N+1
                u(i) = sin(2.0_fp * pi * x(i))
            end do
        case (2) ! Discontinuous Step / Square
            do i = 0, N+1
                if (x(i) >= (1.0_fp/3.0_fp) .and. x(i) <= (2.0_fp/3.0_fp)) then
                    u(i) = 1.0_fp
                else
                    u(i) = -1.0_fp
                end if
            end do
        case (3) ! Heat/Diffusion
            ! u_i = 0.0 for interior (1..N)
            ! Boundary Conditions immediately: u_0 = 0.0, u_{N+1} = 100.0
            do i = 1, N
                u(i) = 0.0_fp
            end do
            u(0) = 0.0_fp
            u(N+1) = 100.0_fp
        case default
            print *, "Error: Unknown ic_type", ic_type
            stop
        end select

        ! Time Step Calculation
        if (abs(kappa) <= epsilon(0.0_fp)) then
            ! Advection only
            if (abs(a) > epsilon(0.0_fp)) then
                dt = cfl * dx / abs(a)
            else
                print *, "Error: a is zero and kappa is zero. Cannot determine dt."
                stop
            end if
        else
            ! Diffusion enabled
            if (abs(a) > epsilon(0.0_fp)) then
                dt_adv = dx / abs(a)
            else
                dt_adv = huge(1.0_fp)
            end if

            dt_diff = (dx**2) / (2.0_fp * kappa)

            dt = cfl * min(dt_adv, dt_diff)
        end if

    end subroutine initialize

end module problemSetup
