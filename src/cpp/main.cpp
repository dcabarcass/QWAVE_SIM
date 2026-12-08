#include "../headers/headers.h"

Metadata data;
hdf5::file::File hdfFile;
hdf5::node::Group root_group;

int main(int argc, char** argv) {
    std::cout << "C++ is online!" << std::endl;
    if (argc < 2) {
        std::cerr << "Error: Missing Name" << std::endl;
        return 1;
    }

    std::filesystem::path config_path = std::filesystem::absolute(argv[0]).parent_path() / ".env" / "config.json";
    std::ifstream config_file(config_path);
    json config = json::parse(config_file);
    str sim_path = config.at("Path").at("SIMUPath").get<str>() + argv[1];

    hdfFile = hdf5::file::open(sim_path, hdf5::file::AccessFlags::ReadWrite);
    root_group = hdfFile.root();

    root_group.attributes["sim_name"].read(data.sim_name);
    root_group.attributes["S"].read(data.S);
    root_group.attributes["f"].read(data.f);
    root_group.attributes["A"].read(data.A);
    root_group.attributes["t"].read(data.t);
    root_group.attributes["m"].read(data.m);
    root_group.attributes["q"].read(data.q);
    root_group.attributes["dr"].read(data.dr);
    root_group.attributes["dt"].read(data.dt);
    root_group.attributes["sim_3D"].read(data.sim_3D);

    hdf5::node::Dataset dataset_phase = root_group.get_dataset("/conditions/WaveProfile_phase");
    hdf5::node::Dataset dataset_amplt = root_group.get_dataset("/conditions/WaveProfile_amplt");

    size_t S = data.S;
    long   D = data.sim_3D ? S * S * S : S * S;

    vec_c psi_old(D, 0);
    vec_d   phase(D, 0); dataset_phase.read(phase);
    vec_d   amplt(D, 0); dataset_amplt.read(amplt);
    vec_d   V(D, 0);

    if (root_group.has_dataset("/conditions/Potential")) {
        hdf5::node::Dataset dataset_potential = root_group.get_dataset("/conditions/Potential");
        dataset_potential.read(V);
    }

    for (long i = 0; i < D; i++) {
        psi_old[i] = std::polar(amplt[i], phase[i]);
    }

    simulate_wave(psi_old, V);

    return 0;
}