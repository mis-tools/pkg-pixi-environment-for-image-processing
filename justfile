ws := "debian/opt/pixi/ip-workspace"

dwn:
    wget https://github.com/prefix-dev/pixi/releases/download/v0.63.2/pixi-x86_64-unknown-linux-musl.tar.gz
    echo "b2a9e26bb6c80fe00618a02e7198dec222e1fbcec61e04c11b6e6538089ab100  pixi-x86_64-unknown-linux-musl.tar.gz" > pixi-x86_64-unknown-linux-musl.tar.gz.sha256
    sha256sum -c pixi-x86_64-unknown-linux-musl.tar.gz.sha256
    tar xzf pixi-x86_64-unknown-linux-musl.tar.gz

init:
    ./pixi init {{ws}}
    sed -i 's/authors = .*$/authors = ["Author <author@example.com>"]/' {{ws}}/pixi.toml
    sed -i 's/version = .*$/version = "1.0.0"/' {{ws}}/pixi.toml

clean:
    rm -rf {{ws}}


add_feature_base_python: init
    ./pixi add -m {{ws}} --feature base_python  \
    python=3.14


add_feature_seg_t1: init
    ./pixi add -q -m {{ws}} --feature seg-t1 --pypi \
    portalocker
add_env_seg_t1: add_feature_base_python add_feature_seg_t1
    ./pixi workspace -q -m {{ws}} environment add env-seg-t1 \
    --feature base_python --feature seg-t1
install_env_seg_t1: add_env_seg_t1
    ./pixi install -m {{ws}} --environment env-seg-t1
install_locked_env_seg_t1:
    ./pixi install --locked -m {{ws}} --environment env-seg-t1


add_feature_statistics: init
    ./pixi add -q -m {{ws}} --feature statistics \
    h5py \
    packaging \
    pandas

    ./pixi add -q -m {{ws}} --feature statistics --pypi \
    portalocker \
    scikit-learn
add_env_statistics: add_feature_base_python add_feature_statistics
    ./pixi workspace -q -m {{ws}} environment add env-statistics \
    --feature base_python --feature statistics
install_env_statistics: add_env_statistics
    ./pixi install -m {{ws}} --environment env-statistics
install_locked_env_statistics:
    ./pixi install --locked -m {{ws}} --environment env-statistics


add_feature_ioconverter: init
    ./pixi add -q -m {{ws}} --feature ioconverter --pypi \
    portalocker \
    itk \
    pydicom
add_env_ioconverter: add_feature_base_python add_feature_ioconverter
    ./pixi workspace -q -m {{ws}} environment add env-ioconverter \
    --feature base_python --feature ioconverter
install_env_ioconverter: add_env_ioconverter
    ./pixi install -m {{ws}} --environment env-ioconverter
install_locked_env_ioconverter:
    ./pixi install --locked -m {{ws}} --environment env-ioconverter


add_feature_reportgeneration: init
    ./pixi add -q -m {{ws}} --feature reportgeneration \
    pango \
    pandas
    ./pixi add -q -m {{ws}} --feature reportgeneration --pypi \
    portalocker \
    parmap \
    weasyprint \
    jsonschema \
    matplotlib \
    scipy \
    itk \
    simpleitk \
    jinja2
add_env_reportgeneration: add_feature_base_python add_feature_reportgeneration
    ./pixi workspace -q -m {{ws}} environment add env-reportgeneration \
    --feature base_python --feature reportgeneration
install_env_reportgeneration: add_env_reportgeneration
    ./pixi install -m {{ws}} --environment env-reportgeneration
install_locked_env_reportgeneration:
    ./pixi install --locked -m {{ws}} --environment env-reportgeneration


add_feature_pipeline: init
    ./pixi add -q -m {{ws}} --feature pipeline --pypi \
    portalocker \
    jsonschema \
    nvitop
add_env_pipeline: add_feature_base_python add_feature_pipeline add_feature_ioconverter
    ./pixi workspace -q -m {{ws}} environment add env-pipeline \
    --feature base_python --feature pipeline --feature ioconverter
install_env_pipeline: add_env_pipeline
    ./pixi install -m {{ws}} --environment env-pipeline
install_locked_env_pipeline:
    ./pixi install --locked -m {{ws}} --environment env-pipeline


add_env_full: add_feature_base_python add_feature_seg_t1 add_feature_statistics add_feature_pipeline add_feature_reportgeneration add_feature_ioconverter
    ./pixi workspace -q -m {{ws}} environment add env-full \
    --feature base_python --feature pipeline --feature ioconverter --feature seg-t1 --feature statistics --feature reportgeneration
install_env_full: add_env_full
    ./pixi install -m {{ws}} --environment env-full
install_locked_env_full:
    ./pixi install --locked -m {{ws}} --environment env-full


add_feature_pipeline_testing: init
    ./pixi add -q -m {{ws}} --feature pipeline-testing --pypi \
    pytest allure-pytest pytest-xdist flake8
add_env_pipeline_testing: add_feature_base_python add_feature_seg_t1 add_feature_statistics add_feature_pipeline add_feature_reportgeneration add_feature_ioconverter add_feature_pipeline_testing
    ./pixi workspace -q -m {{ws}} environment add env-pipeline-testing \
    --feature base_python --feature pipeline --feature ioconverter --feature seg-t1 --feature statistics --feature reportgeneration --feature pipeline-testing
install_env_pipeline_testing: add_env_pipeline_testing
    ./pixi install -m {{ws}} --environment env-pipeline-testing
install_locked_env_pipeline_testing:
    ./pixi install --locked -m {{ws}} --environment env-pipeline-testing


install_env_all: install_env_full install_env_seg_t1 install_env_statistics install_env_reportgeneration install_env_pipeline install_env_ioconverter install_env_pipeline_testing

install_locked_env_all: install_locked_env_full install_locked_env_seg_t1 install_locked_env_statistics install_locked_env_reportgeneration install_locked_env_pipeline install_locked_env_ioconverter install_locked_env_pipeline_testing
