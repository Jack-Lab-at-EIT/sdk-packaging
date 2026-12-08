#include <vtkCellData.h>
#include <vtkCellType.h>
#include <vtkDoubleArray.h>
#include <vtkFieldData.h>
#include <vtkHDFReader.h>
#include <vtkHDFWriter.h>
#include <vtkIdList.h>
#include <vtkNew.h>
#include <vtkPointData.h>
#include <vtkPoints.h>
#include <vtkUnstructuredGrid.h>

#include <array>
#include <cstddef>
#include <iostream>

int main(int argc, char* argv[]) {
    if (argc != 2) {
        std::cerr << "usage: vtkhdf_round_trip <output.vtkhdf>\n";
        return 2;
    }

    const std::array<std::array<double, 3>, 4> coordinates{
        {{0., 0., 0.}, {1.25, 0., 0.}, {0., 2.5, 0.}, {0., 0., 3.75}}};
    vtkNew<vtkPoints> points;
    points->SetDataTypeToDouble();
    for (const auto& coordinate : coordinates) {
        points->InsertNextPoint(coordinate.data());
    }

    const std::array<vtkIdType, 4> nodes{0, 1, 2, 3};
    vtkNew<vtkUnstructuredGrid> grid;
    grid->SetPoints(points);
    grid->Allocate(1);
    grid->InsertNextCell(VTK_TETRA, static_cast<vtkIdType>(nodes.size()), nodes.data());

    const std::array<double, 4> temperatures{310.25, 312.5, 315.75, 316.5};
    vtkNew<vtkDoubleArray> temperature;
    temperature->SetName("temperature_K");
    for (double value : temperatures) {
        temperature->InsertNextValue(value);
    }
    grid->GetPointData()->AddArray(temperature);

    vtkNew<vtkDoubleArray> pressure;
    pressure->SetName("pressure_gauge_Pa");
    pressure->InsertNextValue(2.5e6);
    grid->GetCellData()->AddArray(pressure);

    vtkNew<vtkDoubleArray> scale;
    scale->SetName("panta_mm_per_unit");
    scale->InsertNextValue(1000.);
    grid->GetFieldData()->AddArray(scale);

    vtkNew<vtkHDFWriter> writer;
    writer->SetFileName(argv[1]);
    writer->SetCompressionLevel(6);
    writer->SetInputDataObject(grid);
    if (writer->Write() == 0) {
        std::cerr << "could not write compressed VTKHDF grid\n";
        return 1;
    }

    vtkNew<vtkHDFReader> reader;
    reader->SetFileName(argv[1]);
    reader->Update();
    auto* roundtrip = vtkUnstructuredGrid::SafeDownCast(reader->GetOutputDataObject(0));
    if (!roundtrip || roundtrip->GetNumberOfPoints() != 4 || roundtrip->GetNumberOfCells() != 1 ||
        roundtrip->GetCellType(0) != VTK_TETRA) {
        std::cerr << "VTKHDF returned an unexpected mesh\n";
        return 1;
    }

    vtkNew<vtkIdList> cell;
    roundtrip->GetCellPoints(0, cell);
    auto* point_field = vtkDoubleArray::SafeDownCast(
        roundtrip->GetPointData()->GetArray("temperature_K"));
    auto* cell_field = vtkDoubleArray::SafeDownCast(
        roundtrip->GetCellData()->GetArray("pressure_gauge_Pa"));
    auto* coordinate_scale = vtkDoubleArray::SafeDownCast(
        roundtrip->GetFieldData()->GetArray("panta_mm_per_unit"));
    if (cell->GetNumberOfIds() != 4 || !point_field || point_field->GetNumberOfTuples() != 4 ||
        !cell_field || cell_field->GetNumberOfTuples() != 1 || cell_field->GetValue(0) != 2.5e6 ||
        !coordinate_scale || coordinate_scale->GetNumberOfTuples() != 1 ||
        coordinate_scale->GetValue(0) != 1000.) {
        std::cerr << "VTKHDF returned unexpected field tuples\n";
        return 1;
    }
    for (vtkIdType index = 0; index < 4; ++index) {
        const auto row = static_cast<std::size_t>(index);
        std::array<double, 3> point{};
        roundtrip->GetPoint(index, point.data());
        if (point != coordinates[row] || cell->GetId(index) != nodes[row] ||
            point_field->GetValue(index) != temperatures[row]) {
            std::cerr << "VTKHDF changed point coordinates, connectivity, or field values\n";
            return 1;
        }
    }
}
