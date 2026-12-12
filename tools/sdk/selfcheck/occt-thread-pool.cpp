#include <OSD_ThreadPool.hxx>

#include <algorithm>
#include <array>
#include <atomic>
#include <barrier>
#include <iostream>

int main() {
  OSD_ThreadPool pool(2);
  pool.SetNbDefaultThreadsToLaunch(2);
  OSD_ThreadPool::Launcher launcher(pool);
  if (launcher.NbThreads() != 2) {
    std::cerr << "OCCT thread pool did not reserve two threads\n";
    return 1;
  }

  std::barrier started(2);
  std::array<std::atomic<bool>, 2> seen{};
  std::array<int, 32> values{};
  launcher.Perform(0, static_cast<int>(values.size()),
                   [&](int thread, int index) {
                     if (!seen.at(thread).exchange(true)) {
                       started.arrive_and_wait();
                     }
                     values.at(index) = 1;
                   });

  if (!std::all_of(values.begin(), values.end(),
                   [](int value) { return value == 1; })) {
    std::cerr << "OCCT thread pool did not process every input\n";
    return 1;
  }
}
