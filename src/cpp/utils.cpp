#include "../headers/headers.h"
#include <algorithm>
#include <cstdio>
#include <limits>     
#include <stdexcept>

inline size_t idx3(size_t i, size_t j, size_t k, size_t S) {
    return (i * S + j) * S + k;      // k es el índice más rápido
}
inline size_t idx2(size_t i, size_t j, size_t S) {
    return i * S + j;
}

hdf5::node::Dataset create_solution_dataset( const hdf5::node::Group& solutions, const std::string& name, size_t x_size, size_t y_size, size_t z_size, size_t time_size){
    hdf5::property::LinkCreationList    link_properties;
    hdf5::property::DatasetCreationList creation_properties;
    creation_properties.layout(hdf5::property::DatasetLayout::Chunked);
    creation_properties.chunk({
        std::min<size_t>(x_size, 16),
        std::min<size_t>(y_size, 16),
        std::min<size_t>(z_size, 16),
        1
    });

    hdf5::node::Dataset dataset(
        solutions, name,
        hdf5::datatype::create<double>(),
        hdf5::dataspace::Simple({x_size, y_size, z_size, time_size}),
        link_properties, creation_properties);
    dataset.attributes.create<std::string>("axis_order").write("x,y,z,time");
    return dataset;
}

void write_frame(
    hdf5::node::Dataset& dataset,
    const vec_d& values,
    size_t x_size, size_t y_size, size_t z_size,
    size_t time_index) {
    
    hdf5::dataspace::Hyperslab selection{
        {0, 0, 0, time_index},
        {x_size, y_size, z_size, 1},
        {1, 1, 1, 1},
        {1, 1, 1, 1}
    };

    dataset.write(values, selection);
}

complex hermitian_dot(const vec_c& u, const vec_c& v){
    complex s(0.0, 0.0);
    const size_t n = u.size();
    for (size_t k = 0; k < n; ++k) {s += std::conj(u[k]) * v[k];}
    return s;
}

double norm_square(const vec_c& v) {
    double s = 0.0;
    for (size_t k = 0; k < v.size(); ++k) {s += std::norm(v[k]);}
    return s;
}

double norm(const vec_c& v) {
    return std::sqrt(norm_square(v));
}


void compute_diag(const vec_c& V, vec_c& diag) {
    const double c = (h_bar * h_bar) / (2.0 * data.m * data.dr * data.dr);
    const double dc = data.sim_3D ? 6.0 * c : 4.0 * c;
    const complex base(dc, 0.0);
    const size_t N = V.size();
    diag.resize(N);
    for (size_t n = 0; n < N; ++n) diag[n] = base + V[n];
}

void Hamiltoniano(const vec_c& v, vec_c& Hv, const vec_c& diag) {
    std::fill(Hv.begin(), Hv.end(), complex(0.0, 0.0));
    
    const size_t S = data.S;
    const double c = (h_bar * h_bar) / (2.0 * data.m * data.dr * data.dr);
    const complex c_c(c, 0.0);

    if (data.sim_3D) {
        const size_t S2 = S * S;
        for (size_t i = 1; i + 1 < S; ++i) {
            const size_t ib = i * S2;
            for (size_t j = 1; j + 1 < S; ++j) {
                size_t id = ib + j * S + 1;      // k = 1
                for (size_t k = 1; k + 1 < S; ++k, ++id) {
                    // id-1 (k-1), id+1 (k+1), id-S (j-1), id+S (j+1),
                    // id-S2 (i-1), id+S2 (i+1)
                    const complex sum =
                        v[id-1] + v[id+1] + v[id-S] + v[id+S]
                        + v[id-S2] + v[id+S2];
                    Hv[id] = diag[id] * v[id] - c_c * sum;
                }
            }
        }
    } else {
        for (size_t i = 1; i + 1 < S; ++i) {
            const size_t ib = i * S;
            for (size_t j = 1; j + 1 < S; ++j) {
                const size_t id = ib + j;
                const complex sum = v[id-1] + v[id+1] + v[id-S] + v[id+S];
                Hv[id] = diag[id] * v[id] - c_c * sum;
            }
        }
    }

}


void Matrix_A(const vec_c& v, vec_c& Av, const vec_c& diag, vec_c& scratch, double dt) {
    Hamiltoniano(v, scratch, diag);
    
    const complex alpha(0.0, dt / (2.0 * h_bar));
    for (size_t n = 0; n < v.size(); ++n)
        Av[n] = v[n] + alpha * scratch[n];
}

void Matrix_B(const vec_c& v, vec_c& Bv, const vec_c& diag, vec_c& scratch, double dt) {
    Hamiltoniano(v, scratch, diag);
    
    const complex alpha(0.0, dt / (2.0 * h_bar));
    for (size_t n = 0; n < v.size(); ++n)
        Bv[n] = v[n] - alpha * scratch[n];
}

// G tal que  G * [f; g] = [r; 0]
static Givens compute_givens(complex f, complex g, complex& r) {
    Givens G;
    if (g == complex(0.0, 0.0)) { G.c = 1.0; G.s = complex(0.0, 0.0); r = f; return G; }
    if (f == complex(0.0, 0.0)) {
        G.c = 0.0;
        G.s = std::conj(g) / std::abs(g);
        r   = complex(std::abs(g), 0.0);
        return G;
    }
    const double af = std::abs(f), ag = std::abs(g);
    const double nn = std::sqrt(af*af + ag*ag);
    const complex phase_f = f / af;
    G.c = af / nn;
    G.s = phase_f * std::conj(g) / nn;
    r   = phase_f * nn;
    return G;
}


// [a; b] <- G * [a; b]
static void apply_givens(const Givens& G, complex& a, complex& b) {
    const complex na =  G.c * a +  G.s * b;
    const complex nb = -std::conj(G.s) * a + G.c * b;
    a = na; b = nb;
}

double gmres(ApplyFn apply_A_op, const vec_c& b, vec_c& x,
             int m_max, int max_restart, double tol, size_t N)
{
    thread_local std::vector<vec_c> Q, Htilde;
    thread_local std::vector<Givens> Giv;
    thread_local vec_c g, r, w, temp;

    if ((int)Q.size() != m_max + 1 ||
        (!Q.empty() && Q[0].size() != N)) {
        Q.assign(m_max + 1, vec_c(N, complex(0.0, 0.0)));
        Htilde.assign(m_max + 1, std::vector<complex>(m_max, complex(0.0, 0.0)));
        g.assign(m_max + 1, complex(0.0, 0.0));
        Giv.assign(m_max, Givens{});
        r.assign(N, complex(0.0, 0.0));
        w.assign(N, complex(0.0, 0.0));
        temp.assign(N, complex(0.0, 0.0));
    }

    const double b_norm  = std::max(norm(b), 1e-300);
    const double tol_abs = tol * b_norm;

    for (int restart = 0; restart <= max_restart; ++restart) {
        // r = b - A x   (verificación true residual, A incluye M^{-1})
        apply_A_op(x, temp);
        for (size_t n = 0; n < N; ++n) r[n] = b[n] - temp[n];
        const double beta = norm(r);
        if (beta <= tol_abs) return beta;

        for (size_t n = 0; n < N; ++n) Q[0][n] = r[n] / beta;

        for (auto& row : Htilde) std::fill(row.begin(), row.end(), complex(0.0, 0.0));
        std::fill(g.begin(), g.end(), complex(0.0, 0.0));
        g[0] = complex(beta, 0.0);

        int    m_used = 0;
        double res    = beta;

        for (int j = 0; j < m_max; ++j) {
            apply_A_op(Q[j], w);

            for (int i = 0; i <= j; ++i) {
                Htilde[i][j] = hermitian_dot(Q[i], w);
                const complex h = Htilde[i][j];
                for (size_t n = 0; n < N; ++n)
                    w[n] -= h * Q[i][n];
            }
            const double h_next = norm(w);
            Htilde[j+1][j] = complex(h_next, 0.0);

            for (int i = 0; i < j; ++i)
                apply_givens(Giv[i], Htilde[i][j], Htilde[i+1][j]);

            complex r_val;
            Giv[j] = compute_givens(Htilde[j][j], Htilde[j+1][j], r_val);
            Htilde[j][j]   = r_val;
            Htilde[j+1][j] = complex(0.0, 0.0);
            apply_givens(Giv[j], g[j], g[j+1]);

            res    = std::abs(g[j+1]);
            m_used = j + 1;

            const bool breakdown = (h_next < 1e-14);
            if (res <= tol_abs || breakdown) break;

            for (size_t n = 0; n < N; ++n) Q[j+1][n] = w[n] / h_next;
        }

        std::vector<complex> y(m_used, complex(0.0, 0.0));
        for (int i = m_used - 1; i >= 0; --i) {
            complex s = g[i];
            for (int j = i + 1; j < m_used; ++j)
                s -= Htilde[i][j] * y[j];
            y[i] = s / Htilde[i][i];
        }

        // ---------- x ← x + Q_m y ----------
        for (int j = 0; j < m_used; ++j) {
            const complex yj = y[j];
            for (size_t n = 0; n < N; ++n)
                x[n] += Q[j][n] * yj;
        }

        if (res <= tol_abs) return res;
    }

    apply_A_op(x, temp);
    for (size_t n = 0; n < N; ++n) r[n] = b[n] - temp[n];
    const double final_res = norm(r);
    if (final_res > tol_abs)
    std::cerr << "[gmres] WARNING: sin convergencia, res=" << final_res << " tol=" << tol_abs << "\n";
    
    return final_res;
}

void time_step(vec_c& psi, const vec_c& diag, int m_max, double tol, double dt) {
    const size_t N = psi.size();

    thread_local vec_c b, scratch, M_inv, u, v_precond;
    if (b.size() != N) {
        b.assign(N, complex(0,0));
        scratch.assign(N, complex(0,0));
        M_inv.assign(N, complex(0,0));
        u.assign(N, complex(0,0));
        v_precond.assign(N, complex(0,0));
    }

    Matrix_B(psi, b, diag, scratch, dt);

    // Jacobi: M = diag(A), A = I + alpha*H ⇒ A_diag[n] = 1 + alpha*diag[n]
    const complex alpha(0.0, dt / (2.0 * h_bar));

    for (size_t n = 0; n < N; ++n) {
        const complex A_d = complex(1.0, 0.0) + alpha * diag[n];
        const double ad   = std::abs(A_d);
        M_inv[n] = (ad > 1e-30) ? complex(1.0, 0.0) / A_d : complex(1.0, 0.0);
    }

    // Right-precondicionado: resolver A M^{-1} u = b, con x = M^{-1} u
    // Semilla en u-space: u0 = M x0 = x0 ./ M_inv
    for (size_t n = 0; n < N; ++n) u[n] = psi[n] / M_inv[n];

    auto apply_AMinv = [&](const vec_c& v, vec_c& Av) {
        for (size_t n = 0; n < N; ++n) v_precond[n] = v[n] * M_inv[n];
        Matrix_A(v_precond, Av, diag, scratch, dt);
    };

    gmres(apply_AMinv, b, u, m_max, 5, tol, N);

    for (size_t n = 0; n < N; ++n) psi[n] = u[n] * M_inv[n];
}

void run_simulation(vec_c& psi, const vec_c& V) {
    const size_t S            = data.S;
    const size_t x_size       = S;
    const size_t y_size       = S;
    const size_t z_size       = data.sim_3D ? S : 1;
    const size_t spatial_size = x_size * y_size * z_size;
    const size_t frame_count  = data.f;

    const int    m_max = 12;
    const double tol   = 1e-10;

    vec_c diag;
    compute_diag(V, diag);

    hdf5::node::Group root      = hdfFile.root();
    hdf5::node::Group solutions = root.exists("solutions")
        ? root.get_group("solutions")
        : root.create_group("solutions");

    const char* output_names[] = { "Wave_amplt", "Wave_phase", "Wave_real", "WaveFunction" };
    for (const char* name : output_names)
        if (solutions.exists(name)) solutions.remove(name);
    if (solutions.exists("Time")) solutions.remove("Time");

    hdf5::node::Dataset amplitude_dataset = create_solution_dataset(
        solutions, "Wave_amplt", x_size, y_size, z_size, frame_count);
    hdf5::node::Dataset phase_dataset = create_solution_dataset(
        solutions, "Wave_phase", x_size, y_size, z_size, frame_count);
    hdf5::node::Dataset real_dataset = create_solution_dataset(
        solutions, "Wave_real",  x_size, y_size, z_size, frame_count);
    hdf5::node::Dataset norm_squared_dataset = create_solution_dataset(
        solutions, "Wave_norm_squared",  x_size, y_size, z_size, frame_count);

    vec_d amplitude(spatial_size), phase(spatial_size), real_part(spatial_size), norm_squared(spatial_size);

    const auto save_frame = [&](const vec_c& state, size_t time_index) {
        for (size_t i = 0; i < spatial_size; ++i) {
            amplitude[i] = std::abs(state[i]);
            phase[i]     = std::arg(state[i]);
            real_part[i] = std::real(state[i]);
            norm_squared[i] = std::norm(state[i]) / (data.A * data.A);
        }
        write_frame(amplitude_dataset, amplitude, x_size, y_size, z_size, time_index);
        write_frame(phase_dataset,     phase,     x_size, y_size, z_size, time_index);
        write_frame(real_dataset,      real_part, x_size, y_size, z_size, time_index);
        write_frame(norm_squared_dataset, norm_squared, x_size, y_size, z_size, time_index);
    };

    std::vector<double> times(frame_count);
    for (size_t f = 0; f < frame_count; ++f)
        times[f] = data.t * static_cast<double>(f) / static_cast<double>(frame_count - 1);

    size_t next_frame = 0;
    save_frame(psi, next_frame++);

    double simulation_time = 0.0;
    vec_c  psi_prev = psi;
    vec_c  frame_state(spatial_size);

    while (simulation_time < data.t && next_frame < frame_count) {
        const double previous_time = simulation_time;
        const double step_dt       = std::min(data.dt, data.t - previous_time);
        if (!(step_dt > 0.0)) break;

        psi_prev = psi;
        time_step(psi, diag, m_max, tol, step_dt);

        const double next_time = previous_time + step_dt;

        // Guardar todos los frames cuyos tiempos cayeron en (previous_time, next_time]
        const double t_tol = 32.0 * std::numeric_limits<double>::epsilon()
                             * std::max({std::abs(previous_time),
                                         std::abs(next_time), std::abs(data.t)});
        while (next_frame < frame_count &&
               times[next_frame] <= next_time + t_tol) {
            const double frac = std::clamp(
                (times[next_frame] - previous_time) / step_dt, 0.0, 1.0);
            for (size_t i = 0; i < spatial_size; ++i)
                frame_state[i] = psi_prev[i] + frac * (psi[i] - psi_prev[i]);
            save_frame(frame_state, next_frame++);
        }

        simulation_time = std::min(data.t, next_time);
    }

    if (next_frame != frame_count)
        throw std::runtime_error("No se generaron todos los frames esperados.");

    std::cout << "Saved " << frame_count << " solution frames." << std::endl;
}

void simulate_wave(const vec_c& psi_old, const vec_d& potential) {
    vec_c psi(psi_old);

    vec_c V(potential.size());
    for (size_t n = 0; n < potential.size(); ++n)
        V[n] = complex(potential[n], 0.0);

    run_simulation(psi, V);
}