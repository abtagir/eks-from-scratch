output "cluster_name" {
  value = aws_eks_cluster.this.name
}
output "cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}
output "cluster_certificate_authority" {
  value = aws_eks_cluster.this.certificate_authority[0].data
}
output "nodegroup_arn" {
  value = aws_eks_node_group.spot_nodes.arn
}
output "cluster_sg_you_created" {
  value = aws_security_group.eks_cluster_sg.id
}
output "node_sg_you_created" {
  value = aws_security_group.eks_node_sg.id
}
output "primary_cluster_sg_id" {
  value = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}
