```sql
/*
=========================================================
LeetCode Problem : 1325
Problem Name     : Delete Leaves With a Given Value
Difficulty       : Medium
Topics           : Binary Tree, Recursion,
                   Postorder Traversal, Tree Data Structure

GitHub Path:
06-LeetCode/Medium/1325-delete-leaves-with-a-given-value.sql
=========================================================


1. PROBLEM STATEMENT
---------------------------------------------------------

We are given the root of a binary tree and an integer
target.

Write a solution to delete all leaf nodes having
the value equal to target.

A leaf node is a node that has no left or right child.

Important:

1. Delete only leaf nodes whose value equals target.
2. After deleting a leaf, its parent may become a leaf.
3. If the parent now becomes a leaf and its value
   equals target, delete it as well.
4. Continue until no more qualifying leaf nodes exist.

Return the root of the modified binary tree.


2. TABLE STRUCTURE
---------------------------------------------------------

This is a binary tree problem.

TreeNode:

Column      Data Type       Description
---------------------------------------------------------
val         INT             Node value
left        TreeNode        Left child
right       TreeNode        Right child

There is no relational database table in this problem.
It is a tree traversal problem.


3. SAMPLE DATA
---------------------------------------------------------

Input:

root = [1,2,3,2,null,2,4]
target = 2

Binary tree representation:

             1
            / \
           2   3
          /   / \
         2   2   4

The leaf nodes having value 2 are deleted first.

After deleting the leftmost and right-side leaf
nodes with value 2, the tree becomes:

             1
            / \
           2   3
                \
                 4

The remaining node with value 2 is now a leaf.
It must also be deleted.


4. EXPECTED OUTPUT
---------------------------------------------------------

[1,null,3,null,4]

Modified tree:

       1
        \
         3
          \
           4


5. RECOMMENDED SOLUTION USING POSTORDER RECURSION
---------------------------------------------------------

This problem is not a relational SQL problem.

LeetCode 1325 requires a binary tree algorithm.
The following is the standard Python solution.

class Solution:
    def removeLeafNodes(self, root, target):

        if root is None:
            return None

        # Process left subtree
        root.left = self.removeLeafNodes(
            root.left,
            target
        )

        # Process right subtree
        root.right = self.removeLeafNodes(
            root.right,
            target
        )

        # Delete the node if it is now a matching leaf
        if (
            root.left is None
            and root.right is None
            and root.val == target
        ):
            return None

        return root


6. STEP-BY-STEP EXPLANATION
---------------------------------------------------------

STEP 1: CHECK WHETHER THE NODE IS NULL

Python:

if root is None:
    return None

If the current node does not exist, return None.

This is the base condition for recursion.


STEP 2: PROCESS THE LEFT SUBTREE

Python:

root.left = self.removeLeafNodes(
    root.left,
    target
)

Recursively process the left subtree.

The returned subtree is assigned back to root.left.


STEP 3: PROCESS THE RIGHT SUBTREE

Python:

root.right = self.removeLeafNodes(
    root.right,
    target
)

Recursively process the right subtree.

The returned subtree is assigned back to root.right.


STEP 4: CHECK WHETHER THE CURRENT NODE IS A LEAF

Python:

if (
    root.left is None
    and root.right is None
    and root.val == target
):
    return None

At this point, both child subtrees have already
been processed.

If the current node has no children and its value
equals target, delete it by returning None.


STEP 5: RETURN THE CURRENT NODE

Python:

return root

If the node does not satisfy the deletion condition,
return the node with its updated children.


7. ALTERNATIVE SOLUTION USING RECURSIVE FUNCTION
---------------------------------------------------------

def removeLeafNodes(root, target):

    if root is None:
        return None

    left_child = removeLeafNodes(root.left, target)
    right_child = removeLeafNodes(root.right, target)

    root.left = left_child
    root.right = right_child

    if root.left is None and root.right is None:
        if root.val == target:
            return None

    return root


8. WHY POSTORDER TRAVERSAL IS REQUIRED
---------------------------------------------------------

Postorder traversal follows this order:

LEFT SUBTREE
      |
RIGHT SUBTREE
      |
CURRENT NODE

Why is this important?

We must delete the children before checking
whether the parent has become a leaf.

If we check the parent before processing its children,
we may miss nodes that become leaves after deletion.

Example:

       2
      /
     2

If the target is 2:

1. Delete the child node first.
2. The parent now becomes a leaf.
3. Delete the parent as well.

This is why postorder recursion is the correct approach.


9. IMPORTANT CONCEPTS
---------------------------------------------------------

Concept                 Purpose
---------------------------------------------------------
Binary Tree             Hierarchical node structure
Recursion               Processes subtrees
Postorder Traversal     Processes children before parent
Base Condition          Stops recursion at NULL nodes
Leaf Node               Node without children
Tree Modification       Updates left and right children
Return None             Removes a node from the tree


10. COMMON MISTAKES
---------------------------------------------------------

1. Checking the parent before processing its children.

2. Deleting every node having the target value,
   rather than only matching leaf nodes.

3. Forgetting to assign recursive results back
   to root.left and root.right.

4. Not handling an empty tree.

5. Forgetting that deleting a child can make
   its parent a leaf.


11. PRACTICE QUESTIONS
---------------------------------------------------------

1. Find the maximum depth of a binary tree.

2. Count the leaf nodes in a binary tree.

3. Delete all leaf nodes from a binary tree.

4. Invert a binary tree.

5. Find all root-to-leaf paths.

6. Perform inorder, preorder and postorder traversal.


12. KEY TAKEAWAY
---------------------------------------------------------

This problem teaches an important tree-processing pattern:

RECURSION
    |
PROCESS LEFT SUBTREE
    |
PROCESS RIGHT SUBTREE
    |
CHECK CURRENT NODE
    |
DELETE MATCHING LEAF
    |
RETURN MODIFIED TREE

Postorder traversal is useful when the processing
of a parent node depends on the results of its children.


=========================================================
GITHUB CHECK-IN COMMANDS
=========================================================

IMPORTANT:
This is a Python tree algorithm, not an SQL solution.
Do not save Python code with a .sql extension.


```