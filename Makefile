SRCDIR = src
BINDIR = bin
FC = gfortran
FFLAGS = -g -Wall -Wextra -Wimplicit-interface -fimplicit-none -Wno-unused-variable -Wno-unused-function
SRCS = $(wildcard $(SRCDIR)/*.f90)
BINS = $(patsubst $(SRCDIR)/%.f90, $(BINDIR)/%, $(SRCS))

all: $(BINS)

$(BINDIR)/%: $(SRCDIR)/%.f90 | $(BINDIR)
	$(FC) $(FFLAGS) -o $@ $<

$(BINDIR):
	makedir -p $(BINDIR)

clean:
	rm -f $(BINDIR)/*
