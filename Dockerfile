FROM ubuntu:24.04

RUN apt-get update && apt-get -yy install atop bash curl wget
RUN useradd -m -u 1001 -s /bin/bash claude


USER claude
ENV HOME=/home/claude
WORKDIR ${HOME}

RUN curl -fsSL https://claude.ai/install.sh | bash
RUN curl -LO "https://dl.k8s.io/release/v1.30.14/bin/linux/amd64/kubectl"
RUN chmod +x kubectl
RUN mv kubectl ${HOME}/.local/bin

RUN echo "export PATH=\"$HOME/.local/bin:$PATH\"" > ${HOME}/.bashrc
COPY default_prompt.txt ${HOME}
COPY --chmod=+x run.sh ${HOME}
COPY --chmod=+x downloader.sh ${HOME}
ENTRYPOINT ["/bin/bash"]
CMD ["run.sh"]
