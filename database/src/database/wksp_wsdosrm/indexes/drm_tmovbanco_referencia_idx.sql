create index wksp_wsdosrm.drm_tmovbanco_referencia_idx on
    wksp_wsdosrm.drm_tmovbanco (
        movbanco_referencia
    );


-- sqlcl_snapshot {"hash":"be38dc72e5e2eb1ec3149cb9391b27b42705ec5b","type":"INDEX","name":"DRM_TMOVBANCO_REFERENCIA_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TMOVBANCO_REFERENCIA_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TMOVBANCO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>MOVBANCO_REFERENCIA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}