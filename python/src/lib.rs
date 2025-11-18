use geodetic_kernel::geom::distance_wgs84;
use geodetic_kernel::registry::GeodeticRegistry as RustRegistry;
use geodetic_kernel::{Crs, Degrees, Geodetic, Meters, Transform, TransformHandle};
use pyo3::exceptions::PyRuntimeError;
use pyo3::prelude::*;

/// Python class representing a geodetic point with tagged CRS.
#[pyclass]
#[derive(Clone)]
pub struct PyGeodetic {
    #[pyo3(get)]
    lat: f64,
    #[pyo3(get)]
    lon: f64,
    #[pyo3(get)]
    h: f64,
    #[pyo3(get)]
    crs: String,
}

#[pymethods]
impl PyGeodetic {
    #[new]
    pub fn new(lat: f64, lon: f64, h: f64, crs: String) -> Self {
        Self { lat, lon, h, crs }
    }

    pub fn distance_wgs84(&self, other: &PyGeodetic) -> f64 {
        let a = self.to_rust();
        let b = other.to_rust();
        distance_wgs84(&a, &b).0
    }
}

impl PyGeodetic {
    fn to_rust(&self) -> Geodetic {
        Geodetic {
            lat: Degrees(self.lat),
            lon: Degrees(self.lon),
            h: Meters(self.h),
            crs: Crs(self.crs.clone()),
        }
    }

    fn from_rust(g: Geodetic) -> Self {
        Self {
            lat: g.lat.0,
            lon: g.lon.0,
            h: g.h.0,
            crs: g.crs.0,
        }
    }
}

/// Python wrapper around a TransformHandle (scaffolding).
#[pyclass]
pub struct PyTransform {
    inner: TransformHandle,
}

#[pymethods]
impl PyTransform {
    pub fn from_crs(&self) -> String {
        self.inner.from_crs().0.clone()
    }

    pub fn to_crs(&self) -> String {
        self.inner.to_crs().0.clone()
    }

    pub fn forward(&self, p: &PyGeodetic) -> PyGeodetic {
        let out = self.inner.forward(&p.to_rust());
        PyGeodetic::from_rust(out)
    }

    pub fn inverse(&self, p: &PyGeodetic) -> PyGeodetic {
        let out = self.inner.inverse(&p.to_rust());
        PyGeodetic::from_rust(out)
    }

    pub fn max_error(&self) -> f64 {
        self.inner.max_error().0
    }
}

/// Python wrapper for the GeodeticRegistry.
#[pyclass]
pub struct PyGeodeticRegistry {
    inner: RustRegistry,
}

#[pymethods]
impl PyGeodeticRegistry {
    #[new]
    pub fn new() -> Self {
        Self {
            inner: RustRegistry::new(),
        }
    }

    pub fn load_profile(&mut self, path: &str) -> PyResult<String> {
        self.inner
            .load_profile(path)
            .map_err(|e| PyRuntimeError::new_err(format!("load_profile failed: {e}")))
    }

    pub fn get_transform(&self, from_id: &str, to_id: &str) -> PyResult<PyTransform> {
        let tf = self
            .inner
            .get_transform(from_id, to_id)
            .map_err(|e| PyRuntimeError::new_err(format!("get_transform failed: {e}")))?;
        Ok(PyTransform { inner: tf })
    }

    #[allow(clippy::too_many_arguments)]
    pub fn get_transform_with(
        &self,
        from_id: &str,
        to_id: &str,
        trust_mode: Option<&str>,
        epoch: Option<f64>,
        vertical: Option<&str>,
        plugins: Option<Vec<String>>,
    ) -> PyResult<PyTransform> {
        // plugins slice adaption
        let plugin_refs: Option<Vec<&str>> =
            plugins.as_ref().map(|v| v.iter().map(|s| s.as_str()).collect());
        let plugin_slice = plugin_refs.as_deref();

        let tf = self
            .inner
            .get_transform_with(from_id, to_id, trust_mode, epoch, vertical, plugin_slice)
            .map_err(|e| PyRuntimeError::new_err(format!("get_transform_with failed: {e}")))?;
        Ok(PyTransform { inner: tf })
    }
}

#[pymodule]
fn geodetic_native(_py: Python, m: &PyModule) -> PyResult<()> {
    m.add_class::<PyGeodetic>()?;
    m.add_class::<PyTransform>()?;
    m.add_class::<PyGeodeticRegistry>()?;
    m.add("__version__", env!("CARGO_PKG_VERSION"))?;
    Ok(())
}