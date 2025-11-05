SWIG=swig
PYTHON=python3
INCLUDE_DIR=../couchbase-lite-C/build/output/include

all: couchbase_lite_wrap.c _couchbase_lite.so

couchbase_lite_wrap.c: couchbase_lite.i
	$(SWIG) -python -I$(INCLUDE_DIR) couchbase_lite.i

_couchbase_lite.so: couchbase_lite_wrap.c
	$(PYTHON) setup.py build_ext --inplace

clean:
	rm -f couchbase_lite_wrap.c couchbase_lite.py _couchbase_lite.*.so
	rm -rf build
