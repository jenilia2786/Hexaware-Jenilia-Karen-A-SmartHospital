class Node:
    def __init__(self, data):
        self.data = data
        self.left = None
        self.right = None


def insert(root, data):
    if root is None:
        return Node(data)

    if data < root.data:
        root.left = insert(root.left, data)
    elif data > root.data:
        root.right = insert(root.right, data)

    return root


def search(root, data):
    if root is None or root.data == data:
        return root

    if data < root.data:
        return search(root.left, data)

    return search(root.right, data)


def height(root):
    if root is None:
        return 0

    left_height = height(root.left)
    right_height = height(root.right)

    return 1 + max(left_height, right_height)


def inorder(root):
    if root:
        inorder(root.left)
        print(root.data, end=" ")
        inorder(root.right)


hub_codes = ["H50", "H30", "H70", "H20", "H40", "H60", "H80"]

root = None

for hub in hub_codes:
    root = insert(root, hub)

print("Hub Codes:")
inorder(root)

search_hub = "H40"

if search(root, search_hub):
    print("\n\nHub Found:", search_hub)
else:
    print("\n\nHub Not Found")

print("Tree Height:", height(root))

sorted_hubs = ["H10", "H20", "H30", "H40", "H50", "H60", "H70"]

sorted_root = None

for hub in sorted_hubs:
    sorted_root = insert(sorted_root, hub)

print("\nHeight with Sorted Input:", height(sorted_root))
print("Sorted input creates an unbalanced BST with greater height.")