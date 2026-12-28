create index wksp_wsdosrm.drm_tlibronotas_tmarca on
    wksp_wsdosrm.drm_tlibronotas (
        libronotas_tmarca
    );


-- sqlcl_snapshot {"hash":"1af3c5cc96d1e09c9be2308ce74786835d17b64b","type":"INDEX","name":"DRM_TLIBRONOTAS_TMARCA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TLIBRONOTAS_TMARCA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TLIBRONOTAS</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>LIBRONOTAS_TMARCA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}