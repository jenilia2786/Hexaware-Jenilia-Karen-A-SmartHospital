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


def inorder(root):
    if root:
        inorder(root.left)
        print(root.data, end=" ")
        inorder(root.right)


def preorder(root):
    if root:
        print(root.data, end=" ")
        preorder(root.left)
        preorder(root.right)


def postorder(root):
    if root:
        postorder(root.left)
        postorder(root.right)
        print(root.data, end=" ")


claim_ids = [105, 102, 110, 101, 104, 108, 115, 103, 106, 112]

root = None

for claim in claim_ids:
    root = insert(root, claim)

print("Inorder Traversal:")
inorder(root)

print("\nPreorder Traversal:")
preorder(root)

print("\nPostorder Traversal:")
postorder(root)

search_id = 108

if search(root, search_id):
    print("\n\nClaim Found:", search_id)
else:
    print("\n\nClaim Not Found")

empty_root = None

print("\nEmpty Tree Search:", search(empty_root, 100))

print("\nInorder Traversal gives claim IDs in sorted order.")