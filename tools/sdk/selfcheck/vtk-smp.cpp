#include <vtkSMPTools.h>

#include <algorithm>
#include <iostream>
#include <latch>
#include <mutex>
#include <string_view>
#include <thread>
#include <unordered_set>
#include <vector>

int main() {
  if (!vtkSMPTools::SetBackend("STDThread") ||
      std::string_view(vtkSMPTools::GetBackend()) != "STDThread") {
    std::cerr << "VTK SDK lacks the STDThread SMP backend\n";
    return 1;
  }

  vtkSMPTools::Initialize(2);
  std::mutex thread_mutex;
  std::unordered_set<std::thread::id> threads;
  std::latch started(2);
  std::vector<int> values(256);
  vtkSMPTools::For(0, static_cast<vtkIdType>(values.size()), 1,
                   [&](vtkIdType begin, vtkIdType end) {
                     bool first_call;
                     {
                       std::lock_guard lock(thread_mutex);
                       first_call =
                           threads.insert(std::this_thread::get_id()).second &&
                           threads.size() <= 2;
                     }
                     if (first_call) {
                       started.arrive_and_wait();
                     }
                     std::fill(values.begin() + begin, values.begin() + end, 1);
                   });

  if (threads.size() != 2 ||
      !std::all_of(values.begin(), values.end(),
                   [](int value) { return value == 1; })) {
    std::cerr
        << "VTK SMP did not finish with two threads and complete output\n";
    return 1;
  }
}
