FROM ubuntu:24.04

RUN apt-get update && apt-get -yy install atop bash curl wget
RUN curl https://cursor.com/install -fsS | bash
RUN curl -fL https://install-cli.jfrog.io | bash
RUN echo "export PATH=\"$HOME/.local/bin:$PATH\"" > /root/.bashrc
COPY cli-config.json /root/.cursor/
COPY default_prompt.txt /root/
COPY --chmod=+x run.sh /
COPY --chmod=+x downloader.sh /
ENTRYPOINT ["/bin/bash"]
CMD ["/run.sh"]
