SRCDIR = src
BINDIR = bin
FC = gfortran
FFLAGS = -O2 -march=native -Wall -Wextra -Wimplicit-interface -fimplicit-none
SRCS = $(wildcard $(SRCDIR)/*.f90)
BINS = $(patsubst $(SRCDIR)/%.f90, $(BINDIR)/%, $(SRCS))

all: $(BINS)

$(BINDIR)/%: $(SRCDIR)/%.f90 | $(BINDIR)
	$(FC) $(FFLAGS) -o $@ $<

$(BINDIR):
	makedir -p $(BINDIR)

clean:
	rm -f $(BINDIR)/*
