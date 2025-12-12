# 1) Launch template for nodes
resource "aws_launch_template" "node_lt" {
  name_prefix = "${var.cluster_name}-node-lt"

  # Use the latest EKS AL2 AMI automatically (optional: can be set via SSM)
  # If you omit image_id, EKS will select an appropriate AMI for AL2/AL2023 based on ami_type.
  # image_id = "<optional-ami-id>"

  # Simple attachment of SGs at top-level (works fine)
  vpc_security_group_ids = [aws_security_group.eks_node_sg.id]

  # If you prefer to use network_interfaces, use `security_groups` inside that block:
  # network_interfaces {
  #   associate_public_ip_address = true
  #   security_groups             = [aws_security_group.node.id]
  # }

  # Optional: tag instances
  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${var.cluster_name}-node" }
  }

  # Optional: user-data if you want to customize bootstrap later
  # user_data = filebase64("${path.module}/bootstrap.sh")
}
