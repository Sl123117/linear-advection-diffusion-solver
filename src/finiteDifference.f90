module finiteDifference
    use utility, only : fp
    use problemSetup, only : u, u_next, N, a, dt, dx, kappa
    implicit none

contains

    subroutine apply_periodic_boundary()
        u(0) = u(N)
        u(N+1) = u(1)
    end subroutine apply_periodic_boundary

    subroutine apply_diffusion_boundary()
        u(0) = 0.0_fp
        u(N+1) = 100.0_fp
    end subroutine apply_diffusion_boundary

    subroutine solve_advection(scheme_type)
        integer, intent(in) :: scheme_type
        integer :: i
        real(fp) :: coeff

        call apply_periodic_boundary()

        ! Coefficient a * dt / dx (Courant number for advection)
        coeff = a * dt / dx

        do i = 1, N
            select case (scheme_type)
            case (1) ! Upwind
                ! u_i^{n+1} = u_i^n - C * (u_i^n - u_{i-1}^n)
                u_next(i) = u(i) - coeff * (u(i) - u(i-1))
            case (2) ! Centered
                ! u_i^{n+1} = u_i^n - (C/2) * (u_{i+1}^n - u_{i-1}^n)
                u_next(i) = u(i) - (coeff / 2.0_fp) * (u(i+1) - u(i-1))
            case (3) ! Lax-Wendroff
                ! u_i^{n+1} = u_i^n - (C/2)*(u_{i+1}^n - u_{i-1}^n) + (C^2/2)*(u_{i+1}^n - 2u_i^n + u_{i-1}^n)
                u_next(i) = u(i) - (coeff / 2.0_fp) * (u(i+1) - u(i-1)) &
                          + 0.5_fp * (coeff**2) * (u(i+1) - 2.0_fp * u(i) + u(i-1))
            case default
                print *, "Error: Invalid scheme_type in solve_advection"
                stop
            end select
        end do

        u = u_next

    end subroutine solve_advection

    subroutine solve_diffusion()
        integer :: i
        real(fp) :: coeff

        call apply_diffusion_boundary()

        ! Coefficient kappa * dt / dx^2
        coeff = kappa * dt / (dx**2)

        do i = 1, N
            ! u_i^{n+1} = u_i^n + coeff * (u_{i+1}^n - 2u_i^n + u_{i-1}^n)
            u_next(i) = u(i) + coeff * (u(i+1) - 2.0_fp * u(i) + u(i-1))
        end do

        u = u_next

    end subroutine solve_diffusion

end module finiteDifference
