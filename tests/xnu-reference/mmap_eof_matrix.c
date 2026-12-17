// SPDX-License-Identifier: GPL-3.0-or-later
// Records host results for a temporary read-only file mapping. Also builds on Darwin.
#include <fcntl.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

struct __attribute__((packed)) word32 { volatile uint32_t value; };
static int observe(const unsigned char *addr, size_t offset) {
  fflush(stdout);
  pid_t pid = fork();
  if (pid == 0) {
    volatile uint32_t result = ((const struct word32 *)(addr + offset))->value;
    (void)result;
    _exit(0);
  }
  int status;
  if (pid < 0 || waitpid(pid, &status, 0) != pid) return -1;
  if (WIFSIGNALED(status)) return WTERMSIG(status) == SIGBUS ? 100 : 200 + WTERMSIG(status);
  return WIFEXITED(status) && WEXITSTATUS(status) == 0 ? 0 : -1;
}
int main(void) {
  static const size_t sizes[] = {4095, 4096, 8191, 8192, 8193, 16383, 16384};
  static const size_t offsets[] = {4096, 8192, 12288, 16384};
  char path[] = "./mmap-eof-XXXXXX";
  int fd = mkstemp(path);
  if (fd < 0) return 1;
  if (unlink(path) != 0) return 2;
  printf("host_page=%ld\n", sysconf(_SC_PAGESIZE));
  for (size_t i = 0; i < sizeof sizes / sizeof sizes[0]; ++i) {
    if (ftruncate(fd, (off_t)sizes[i]) != 0) return 3;
    void *map = mmap(NULL, 32768, PROT_READ, MAP_PRIVATE, fd, 0);
    if (map == MAP_FAILED) return 4;
    for (size_t j = 0; j < sizeof offsets / sizeof offsets[0]; ++j)
      printf("file=%zu offset=%zu result=%d\n", sizes[i], offsets[j], observe(map, offsets[j]));
    if (munmap(map, 32768) != 0) return 5;
  }
  close(fd);
  return 0;
}
