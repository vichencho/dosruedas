create index wksp_wsdosrm.drm_ttraslado_tusuario_rec on
    wksp_wsdosrm.drm_ttraslado (
        traslado_tusuario_rec
    );


-- sqlcl_snapshot {"hash":"95647bfaeb5d00b6993a7e666f56798a8837793b","type":"INDEX","name":"DRM_TTRASLADO_TUSUARIO_REC","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TTRASLADO_TUSUARIO_REC</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TTRASLADO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>TRASLADO_TUSUARIO_REC</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}