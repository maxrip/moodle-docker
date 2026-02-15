docker-moodle
=============

## **Information**
The following software versions are used:
* moodle stable branch 5.1 (git)
* postgres:18-alpine
* php:8.4-fpm-alpine

## **Configure**: 
```
cp app.env.example app.env
cp db_pg.env.example db_pg.env
cp acme.env.example acme.env
```

Configure **app.env**, **db_pg.env**, **acme.env**

### **acme client for ssl**: 
Read doc:
* [acme.sh(dns-api)](https://github.com/acmesh-official/acme.sh/wiki/dnsapi)
* [acme-companion(dns-api)](https://github.com/nginx-proxy/acme-companion/blob/main/docs/Let's-Encrypt-and-ACME.md#dns-01-acme-challenge)

### **Optional dependency**
```
apt install make
```

## **Start**: 
### **First method (priority)**
```
make up
```
### **Second method**
```
docker compose --env-file .env --env-file db_pg.env --env-file app.env up -d
```