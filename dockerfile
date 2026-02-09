FROM ghcr.io/openclaw/openclaw:2026.1.29  
LABEL "language"="nodejs"  
WORKDIR /app  
COPY entrypoint.sh /home/node/entrypoint.sh  
RUN chmod +x /home/node/entrypoint.sh  
ENTRYPOINT ["/home/node/entrypoint.sh"]  
