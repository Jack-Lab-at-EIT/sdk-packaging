#include <LzmaEnc.h>
#include <LzmaDec.h>
#include <stdlib.h>
#include <string.h>
static void *allocate(ISzAllocPtr p, size_t n) { (void)p; return malloc(n); }
static void release(ISzAllocPtr p, void *v) { (void)p; free(v); }
int main(void) {
  static const Byte input[] = "LZMA SDK round trip: abcabcabcabcabcabc";
  Byte compressed[1024], output[sizeof(input)], properties[LZMA_PROPS_SIZE];
  SizeT compressed_size = sizeof(compressed), output_size = sizeof(output);
  SizeT properties_size = sizeof(properties);
  CLzmaEncProps options;
  ELzmaStatus status;
  const ISzAlloc allocator = { allocate, release };
  LzmaEncProps_Init(&options);
  options.numThreads = 1;
  if (LzmaEncode(compressed, &compressed_size, input, sizeof(input), &options,
                 properties, &properties_size, 0, NULL, &allocator, &allocator) != SZ_OK)
    return 1;
  if (LzmaDecode(output, &output_size, compressed, &compressed_size, properties,
                 (unsigned)properties_size, LZMA_FINISH_END, &status, &allocator) != SZ_OK)
    return 2;
  return output_size != sizeof(input) || memcmp(input, output, sizeof(input)) != 0;
}
