output "clustername" {
  value = module.eks.name
}

output "endpoint" {
value = module.eks.cluster_endpoint
} 

output "cluster_ca_certificate" {
value = module.eks.cluster_certificate_authority_data
} 
