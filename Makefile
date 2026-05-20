FC = gfortran
PYTHON ?= python3
MPLCONFIGDIR ?= .matplotlib-cache
SRC_DIR = src
BUILD_DIR = build
EXE = advect_diff.ex
FFLAGS = -Wall -Wextra -ffree-line-length-none -fPIC -g -fcheck=all -fbacktrace
LFLAGS =

SRCS = $(SRC_DIR)/utility.f90 \
       $(SRC_DIR)/read_initFile.f90 \
       $(SRC_DIR)/problemSetup.f90 \
       $(SRC_DIR)/finiteDifference.f90 \
       $(SRC_DIR)/computeError.f90 \
       $(SRC_DIR)/output.f90 \
       $(SRC_DIR)/advect_diff.f90

OBJ = $(patsubst $(SRC_DIR)/%.f90,$(BUILD_DIR)/%.o,$(SRCS))

$(EXE): $(OBJ)
	$(FC) -o $@ $^ $(LFLAGS) $(FFLAGS)

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.f90 | $(BUILD_DIR)
	$(FC) -c -o $@ $< $(FFLAGS) -J$(BUILD_DIR) -I$(BUILD_DIR)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

.PHONY: run plot figures clean

run: $(EXE)
	./$(EXE)

plot: run
	MPLCONFIGDIR=$(MPLCONFIGDIR) $(PYTHON) scripts/visualize.py

figures: $(EXE)
	MPLCONFIGDIR=$(MPLCONFIGDIR) $(PYTHON) scripts/generate_report.py

clean:
	rm -rf $(EXE) $(BUILD_DIR)
