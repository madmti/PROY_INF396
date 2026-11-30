"""Definicion de modelos (baseline SVM y candidatos)."""

from sklearn.base import BaseEstimator
from sklearn.linear_model import LogisticRegressionCV
from sklearn.neighbors import KNeighborsClassifier
from sklearn.neural_network import MLPClassifier
from sklearn.svm import SVC

BASELINE = "SVM lineal"
NN_FF = "Red FF (2 capas)"


def candidate_models() -> dict[str, BaseEstimator]:
    """Baseline (SVM lineal, como en el paper) y modelos candidatos."""
    return {
        BASELINE: SVC(kernel="linear"),
        "LogReg L2": LogisticRegressionCV(penalty="l2", Cs=5, max_iter=500),
        "LogReg L1": LogisticRegressionCV(penalty="l1", solver="liblinear", Cs=5),
        "KNN (K=7)": KNeighborsClassifier(n_neighbors=7),
    }


def neural_net(seed: int = 0) -> MLPClassifier:
    """Red feed forward con 2 capas ocultas (ReLU) y regularizacion L2.

    Sin parada temprana: con 396 empresas de entrenamiento la validacion interna
    (~40) es muy ruidosa y corta el entrenamiento antes de tiempo. alpha = 10
    elegido en 02_NN_FF.ipynb (el ancho de la red casi no influye).
    """
    return MLPClassifier(
        hidden_layer_sizes=(32, 16),
        alpha=10.0,
        max_iter=1000,
        random_state=seed,
    )
