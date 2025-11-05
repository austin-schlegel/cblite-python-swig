%module couchbase_lite

%{
#define FLPURE
#define FL_NULLABLE
#include "fleece/Fleece.h"
#include "fleece/FLSlice.h"
#include "cbl/CBLBase.h"
#include "cbl/CBLBlob.h"
#include "cbl/CBLDatabase.h"
#include "cbl/CBLDocument.h"
#include "cbl/CBLLog.h"
#include "cbl/CBLQuery.h"
#include "cbl/CBLReplicator.h"


%}

%include "fleece/Fleece.h"
// %include "fleece/FLSlice.h"
// %include "cbl/CBLBase.h"
// %include "cbl/CBLBlob.h"
// %include "cbl/CBLDatabase.h"
// %include "cbl/CBLDocument.h"
// %include "cbl/CBLLog.h"
// %include "cbl/CBLQuery.h"
// %include "cbl/CBLReplicator.h"
