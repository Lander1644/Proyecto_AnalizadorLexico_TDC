CXX      = g++
CXXFLAGS = -std=c++17 -Wall
LDFLAGS = -static # sirve parameter las bibliotecas de C++ dentro del mio.exe
# Esto permito que funcione en cualquier computadora con Windows
mio: mio.tab.c mio.tab.h lex.yy.c main.cpp
	$(CXX) $(CXXFLAGS) -o mio mio.tab.c lex.yy.c main.cpp $(LDFLAGS)

mio.tab.c mio.tab.h: mio.y
	bison -d mio.y

lex.yy.c: mio.l mio.tab.h
	flex -o lex.yy.c mio.l
clean:
	rm -f mio.tab.c mio.tab.h lex.yy.c *.o mio mio.exe pruebas/*.lex

.PHONY: clean
