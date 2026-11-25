CXX      = g++
CXXFLAGS = -std=c++17 -Wall

# --- Etapa 1: prueba de instalación ---
prueba: mio.tab.c mio.tab.h prueba_tokens.yy.c
	$(CXX) $(CXXFLAGS) -o prueba prueba_tokens.yy.c

mio.tab.c mio.tab.h: mio.y
	bison -d mio.y

prueba_tokens.yy.c: prueba_tokens.l mio.tab.h
	flex -o prueba_tokens.yy.c prueba_tokens.l

clean:
	rm -f mio.tab.c mio.tab.h *.yy.c prueba prueba.exe

.PHONY: clean
