az login --tenant <your-tenant-id>
#start back up your vms
az vm start -g procsim-rg -n procsim-db-vm
az vm start -g procsim-rg -n procsim-web-vm

#deallocation your vms
az vm deallocate -g procsim-rg -n procsim-web-vm
az vm deallocate -g procsim-rg -n procsim-db-vm