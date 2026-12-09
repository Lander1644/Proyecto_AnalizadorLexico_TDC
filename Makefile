CXX      = g++
CXXFLAGS = -std=c++17 -Wall

mio: mio.tab.c mio.tab.h lex.yy.c main.cpp
	$(CXX) $(CXXFLAGS) -o mio mio.tab.c lex.yy.c main.cpp

mio.tab.c mio.tab.h: mio.y
	bison -d mio.y

lex.yy.c: mio.l mio.tab.h
	flex -o lex.yy.c mio.l
clean:
	rm -f mio.tab.c mio.tab.h lex.yy.c * .o mio mio.exe

.PHONY: clean
