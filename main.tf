provider "google" {
    project = "sonic-harbor-341309"
    region = "us-south1"
}
#Custom VPC
resource "google_compute_network" "custom_vpc" {
    name = "custom-vpc-network"
    auto_create_subnetworks = false
}
#Subnet1
resource "google_compute_subnetwork" "subnet_1" {
    name = "subnet-1"
    ip_cidr_range = "10.0.1.0/24"
    region = "us-south1"
    network = google_compute_network.custom_vpc.id
}
#Subnet2
resource "google_compute_subnetwork" "subnet_2" {
    name = "subnet-2"
    ip_cidr_range = "10.0.2.0/24"
    region = "us-south1"
    network = google_compute_network.custom_vpc.id 
}
resource "google_compute_instance" "vm_a" {
    name = "vm-zone-a"
    machine_type = "e2-medium"
    zone = "us-south1-a"
    boot_disk {
      initialize_params {
        image = "debian-cloud/debian-11"
      }
    }
    network_interface {
      subnetwork = google_compute_subnetwork.subnet_1.id
    }
}
resource "google_compute_instance" "vm_b" {
    name = "vm-zone-b"
    machine_type = "e2-medium"
    zone = "us-south1-b"
    boot_disk {
      initialize_params {
        image = "debian-cloud/debian-11"
      }
    }
    network_interface {
      subnetwork = google_compute_subnetwork.subnet_2.id
    }
}
# Firewall - allow SSH + HTTP
resource "google_compute_firewall" "allow_ssh_httpnew" {
  name    = "allow-ssh-httpnew"
  network = google_compute_network.custom_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22", "80"]
  }

  source_ranges = ["0.0.0.0/0"]
}