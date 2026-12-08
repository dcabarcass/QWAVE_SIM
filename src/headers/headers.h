#ifndef HEADERS_H
#define HEADERS_H

#include <iostream>
#include <vector>
#include <string>
#include <cmath>
#include <complex>
#include <filesystem>
#include <fstream>
#include <nlohmann/json.hpp>
#include <h5cpp/hdf5.hpp>

typedef std::complex<double> complex;
typedef std::vector<complex> vec_c;
typedef std::vector<double>  vec_d;

using json    = nlohmann::json;
using str     = std::string;
using ApplyFn = std::function<void(const vec_c&, vec_c&)>;

struct Metadata {
    std::string sim_name;
    size_t  S;
    size_t  f;
    double  A;
    double  t;
    double  m;
    double  q;
    double dr;
    double dt;
    bool sim_3D;
};

struct Givens {
    double  c;   // real >= 0
    complex s;
};

extern Metadata data;
extern hdf5::file::File hdfFile;
extern hdf5::node::Group root_group;

double gmres (ApplyFn apply_A_op, const vec_c& b, vec_c& x, int m_max, int max_restart, double tol, size_t N);
double norm_square(const vec_c& v);
double norm(const vec_c& v);
complex hermitian_dot(const vec_c& u, const vec_c& v);
void Hamiltoniano(const vec_c& v, vec_c& Hv, const vec_c& V);
void Matrix_A(const vec_c& v, vec_c& Av, const vec_c& V, vec_c& scratch, double dt);
void Matrix_B(const vec_c& v, vec_c& Av, const vec_c& V, vec_c& scratch, double dt);
void time_step(vec_c& psi, const vec_c& diag, int m_max, double tol, double dt);
void run_simulation (vec_c& psi, const vec_c& V);
void simulate_wave(const vec_c& psi_old, const vec_d& potential);

#define h_bar 1.054571817e-34
#define img complex(0, 1)

#endif