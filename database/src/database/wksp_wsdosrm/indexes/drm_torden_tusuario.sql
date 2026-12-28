create index wksp_wsdosrm.drm_torden_tusuario on
    wksp_wsdosrm.drm_torden (
        orden_tusuario
    );


-- sqlcl_snapshot {"hash":"cbe3be8b527805adfd93a72aeae4870f7a24156d","type":"INDEX","name":"DRM_TORDEN_TUSUARIO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TORDEN_TUSUARIO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TUSUARIO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}