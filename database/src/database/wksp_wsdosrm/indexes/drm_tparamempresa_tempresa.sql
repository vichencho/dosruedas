create index wksp_wsdosrm.drm_tparamempresa_tempresa on
    wksp_wsdosrm.drm_tparamempresa (
        paramempresa_tempresa
    );


-- sqlcl_snapshot {"hash":"737180881fbb3e8be022aad94d04ee5079519110","type":"INDEX","name":"DRM_TPARAMEMPRESA_TEMPRESA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TPARAMEMPRESA_TEMPRESA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TPARAMEMPRESA</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PARAMEMPRESA_TEMPRESA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}