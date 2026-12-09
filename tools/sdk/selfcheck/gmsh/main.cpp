#include <BRepPrimAPI_MakeBox.hxx>
#include <BinTools.hxx>
#include <BinTools_FormatVersion.hxx>
#include <TopoDS_Shape.hxx>
#include <gmsh.h>

#include <cmath>
#include <cstddef>
#include <exception>
#include <fstream>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {

TopoDS_Shape read_shape(int argc, char **argv) {
  TopoDS_Shape shape;
  if (argc > 1) {
    std::ifstream input(argv[1], std::ios::binary);
    if (!input) {
      throw std::runtime_error("cannot open the supplied Panta B-rep");
    }
    BinTools::Read(shape, input);
  } else {
    const auto box = BRepPrimAPI_MakeBox(10., 20., 30.).Shape();
    std::stringstream input(std::ios::in | std::ios::out | std::ios::binary);
    BinTools::Write(box, input, true, false, BinTools_FormatVersion_VERSION_4);
    input.seekg(0);
    BinTools::Read(shape, input);
  }
  if (shape.IsNull()) {
    throw std::runtime_error("invalid binary B-rep");
  }
  return shape;
}

void generate_and_check_tet4() {
  gmsh::option::setNumber("General.NumThreads", 1);
  gmsh::option::setNumber("Mesh.Algorithm3D", 1);
  gmsh::option::setNumber("Mesh.ElementOrder", 1);
  gmsh::option::setNumber("Mesh.MeshSizeMax", 5);
  gmsh::model::mesh::generate(3);
  std::vector<int> types;
  std::vector<std::vector<std::size_t>> element_tags;
  std::vector<std::vector<std::size_t>> node_tags;
  gmsh::model::mesh::getElements(types, element_tags, node_tags, 3);
  if (types != std::vector<int>{4} || element_tags.empty() ||
      node_tags.empty() || element_tags.front().empty() ||
      node_tags.front().size() != 4 * element_tags.front().size()) {
    throw std::runtime_error("expected a nonempty Tet4 mesh");
  }
}

void check_cad(const TopoDS_Shape &shape) {
  gmsh::model::add("cavity");
  gmsh::vectorpair imported;
  gmsh::model::occ::importShapesNativePointer(&shape, imported);
  gmsh::model::occ::synchronize();
  gmsh::vectorpair faces;
  gmsh::model::getEntities(faces, 2);
  if (imported.size() != 1 || imported.front().first != 3 ||
      faces.size() != 6) {
    throw std::runtime_error("unexpected solid or CAD face count");
  }

  double volume = 0.0;
  gmsh::model::occ::getMass(3, imported.front().second, volume);
  if (std::abs(volume - 6000.) > 1e-6) {
    throw std::runtime_error("box volume must be 6000 mm^3");
  }

  generate_and_check_tet4();
  std::vector<int> types;
  std::vector<std::vector<std::size_t>> element_tags;
  std::vector<std::vector<std::size_t>> node_tags;
  for (const auto &face : faces) {
    gmsh::model::mesh::getElements(types, element_tags, node_tags, 2,
                                   face.second);
    if (types != std::vector<int>{2} || element_tags.empty() ||
        element_tags.front().empty()) {
      throw std::runtime_error("CAD face is missing boundary triangles");
    }
  }
}

void check_discrete() {
  gmsh::model::add("discrete");
  const int surface = gmsh::model::addDiscreteEntity(2);
  gmsh::model::mesh::addNodes(
      2, surface, {1, 2, 3, 4},
      {0., 0., 0., 10., 0., 0., 0., 10., 0., 0., 0., 10.});
  gmsh::model::mesh::addElementsByType(surface, 2, {},
                                       {2, 3, 4, 1, 4, 3, 1, 2, 4, 1, 3, 2});
  gmsh::model::mesh::classifySurfaces(40. * std::acos(-1.) / 180., true, false);
  gmsh::model::mesh::createGeometry();

  gmsh::vectorpair faces;
  gmsh::model::getEntities(faces, 2);
  if (faces.size() != 4) {
    throw std::runtime_error("expected four classified discrete faces");
  }
  std::vector<int> tags;
  for (const auto &face : faces) {
    tags.push_back(face.second);
  }
  const int shell = gmsh::model::geo::addSurfaceLoop(tags);
  gmsh::model::geo::addVolume({shell});
  gmsh::model::geo::synchronize();
  generate_and_check_tet4();
}

} // namespace

int main(int argc, char **argv) {
  try {
    const auto shape = read_shape(argc, argv);
    gmsh::initialize(0, nullptr, false);
    std::string runtime_version;
    gmsh::option::getString("General.Version", runtime_version);
    if (runtime_version != GMSH_API_VERSION) {
      throw std::runtime_error("Gmsh library and API header versions differ");
    }
    check_cad(shape);
    gmsh::model::remove();
    check_discrete();
    gmsh::finalize();
    return 0;
  } catch (const std::exception &error) {
    std::cerr << error.what() << '\n';
    return 1;
  }
}
