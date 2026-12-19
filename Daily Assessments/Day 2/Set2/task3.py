from collections import deque

graph = {
    "Registration": ["Assessment"],
    "Assessment": ["Surveyor"],
    "Surveyor": ["Settlement"],
    "Settlement": []
}


def bfs(graph, start, target):
    queue = deque([(start, [start])])
    visited = set()

    while queue:
        node, path = queue.popleft()

        if node == target:
            return path

        if node not in visited:
            visited.add(node)

            for neighbour in graph[node]:
                if neighbour not in visited:
                    queue.append((neighbour, path + [neighbour]))

    return None


def detect_cycle(graph):
    visited = set()
    path = set()

    def dfs(node):
        visited.add(node)
        path.add(node)

        for neighbour in graph[node]:
            if neighbour not in visited:
                if dfs(neighbour):
                    return True
            elif neighbour in path:
                return True

        path.remove(node)
        return False

    for node in graph:
        if node not in visited:
            if dfs(node):
                return True

    return False


print("Claim Approval Graph:")
for stage in graph:
    print(stage, "->", graph[stage])


start = "Registration"
target = "Settlement"

shortest_path = bfs(graph, start, target)

print("\nShortest Approval Path:")
print(" -> ".join(shortest_path))

print("\nCycle Detection:")

if detect_cycle(graph):
    print("Circular dependency detected")
else:
    print("No circular dependency found")


graph["Settlement"].append("Assessment")

print("\nAfter Adding a Circular Dependency:")

if detect_cycle(graph):
    print("Circular dependency detected")
else:
    print("No circular dependency found")