output "clustername" {
value = module.eks.clustername
}
output "cluster_ca_certificate" {
value = module.eks.cluster_ca_certificate
}
output "endpoint" {
value = module.eks.endpoint
}
output "vpc_id" {
value = module.vpc.vpc_id
}
