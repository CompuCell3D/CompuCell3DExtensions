#include "BooleanNetwork.h"
#include "RandomGenerator.h"

// These declarations are referenced by inline engine headers while compiling
// the SWIG module. Keep the bridge's private implementation state local to
// the module; the public CC3D engine remains in its own DLL.
bool Node::override = false;
bool Node::augment = false;
size_t Network::MAX_NODE_SIZE = 0;
size_t RandomGenerator::generated_number_count = 0;
