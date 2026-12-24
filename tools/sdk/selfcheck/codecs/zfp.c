#include <zfp.h>
#include <stdlib.h>
#include <string.h>
int main(void) {
  float input[16], output[16];
  size_t i, capacity, size;
  void *buffer;
  zfp_field *field;
  zfp_stream *zfp;
  bitstream *bits;
  for (i = 0; i < 16; ++i) input[i] = (float)i * 0.25f;
  memset(output, 0, sizeof(output));
  field = zfp_field_1d(input, zfp_type_float, 16);
  zfp = zfp_stream_open(NULL);
  zfp_stream_set_reversible(zfp);
  capacity = zfp_stream_maximum_size(zfp, field);
  buffer = malloc(capacity);
  if (!buffer) return 1;
  bits = stream_open(buffer, capacity);
  zfp_stream_set_bit_stream(zfp, bits);
  zfp_stream_rewind(zfp);
  size = zfp_compress(zfp, field);
  zfp_field_set_pointer(field, output);
  zfp_stream_rewind(zfp);
  if (!size || !zfp_decompress(zfp, field)) return 2;
  stream_close(bits);
  zfp_stream_close(zfp);
  zfp_field_free(field);
  free(buffer);
  return memcmp(input, output, sizeof(input)) != 0;
}
