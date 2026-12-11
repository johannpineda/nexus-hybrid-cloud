import argparse, ipaddress, json

def inventory(local, cloud):
    def host(value): return str(ipaddress.ip_address(value))
    return {"all":{"children":{"onprem":{"hosts":{"local-node":{"ansible_host":host(local)}}},"cloud":{"hosts":{"cloud-node":{"ansible_host":host(cloud)}}}},"vars":{"ansible_user":"ubuntu"}}}
if __name__ == '__main__':
    p=argparse.ArgumentParser(); p.add_argument('--local',required=True); p.add_argument('--cloud',required=True); a=p.parse_args(); print(json.dumps(inventory(a.local,a.cloud),indent=2))
